-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    phone_number TEXT NOT NULL,
    name TEXT,
    email TEXT,
    profile_image_url TEXT,
    is_responder BOOLEAN DEFAULT FALSE,
    is_verified BOOLEAN DEFAULT FALSE,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Contacts table
CREATE TABLE public.contacts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    contact_name TEXT NOT NULL,
    contact_phone TEXT NOT NULL,
    contact_type TEXT NOT NULL CHECK (contact_type IN ('primary', 'secondary')),
    priority INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    can_receive_sos BOOLEAN DEFAULT TRUE,
    can_track_location BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- SOS Alerts table
CREATE TABLE public.sos_alerts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'acknowledged', 'en_route', 'resolved', 'cancelled', 'escalated')),
    incident_id UUID REFERENCES public.incidents(id) ON DELETE SET NULL,
    trigger_lat DOUBLE PRECISION,
    trigger_lng DOUBLE PRECISION,
    trigger_address TEXT,
    battery_level INTEGER NOT NULL DEFAULT 100,
    is_simulated BOOLEAN DEFAULT FALSE,
    escalation_timeout_minutes INTEGER DEFAULT 2,
    acknowledged_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    escalated_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- SOS Locations table (location history)
CREATE TABLE public.sos_locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sos_alert_id UUID NOT NULL REFERENCES public.sos_alerts(id) ON DELETE CASCADE,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    accuracy DOUBLE PRECISION,
    altitude DOUBLE PRECISION,
    speed DOUBLE PRECISION,
    heading DOUBLE PRECISION,
    battery_level INTEGER NOT NULL,
    is_simulated BOOLEAN DEFAULT FALSE,
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- SOS Responders table
CREATE TABLE public.sos_responders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sos_alert_id UUID NOT NULL REFERENCES public.sos_alerts(id) ON DELETE CASCADE,
    contact_id UUID NOT NULL REFERENCES public.contacts(id) ON DELETE CASCADE,
    contact_name TEXT NOT NULL,
    contact_phone TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'acknowledged', 'en_route', 'resolved')),
    current_lat DOUBLE PRECISION,
    current_lng DOUBLE PRECISION,
    current_address TEXT,
    eta_seconds INTEGER,
    distance_to_user DOUBLE PRECISION,
    acknowledged_at TIMESTAMPTZ,
    en_route_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Incidents table (for multi-user SOS grouping)
CREATE TABLE public.incidents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    center_lat DOUBLE PRECISION NOT NULL,
    center_lng DOUBLE PRECISION NOT NULL,
    radius_meters DOUBLE PRECISION DEFAULT 500.0,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'archived')),
    user_count INTEGER DEFAULT 0,
    acknowledged_count INTEGER DEFAULT 0,
    resolved_count INTEGER DEFAULT 0,
    started_at TIMESTAMPTZ DEFAULT NOW(),
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Incident Users table (users in an incident)
CREATE TABLE public.incident_users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    incident_id UUID NOT NULL REFERENCES public.incidents(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    user_name TEXT NOT NULL,
    user_phone TEXT NOT NULL,
    sos_alert_id UUID NOT NULL REFERENCES public.sos_alerts(id) ON DELETE CASCADE,
    last_known_lat DOUBLE PRECISION,
    last_known_lng DOUBLE PRECISION,
    last_known_address TEXT,
    battery_level INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'acknowledged', 'en_route', 'resolved')),
    is_primary_user BOOLEAN DEFAULT FALSE,
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    acknowledged_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_contacts_user_id ON public.contacts(user_id);
CREATE INDEX idx_contacts_type ON public.contacts(contact_type);
CREATE INDEX idx_sos_alerts_user_id ON public.sos_alerts(user_id);
CREATE INDEX idx_sos_alerts_status ON public.sos_alerts(status);
CREATE INDEX idx_sos_alerts_incident_id ON public.sos_alerts(incident_id);
CREATE INDEX idx_sos_locations_alert_id ON public.sos_locations(sos_alert_id);
CREATE INDEX idx_sos_locations_timestamp ON public.sos_locations(timestamp);
CREATE INDEX idx_sos_responders_alert_id ON public.sos_responders(sos_alert_id);
CREATE INDEX idx_incidents_status ON public.incidents(status);
CREATE INDEX idx_incident_users_incident_id ON public.incident_users(incident_id);
CREATE INDEX idx_incident_users_user_id ON public.incident_users(user_id);

-- Row Level Security (RLS) Policies
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sos_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sos_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sos_responders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incident_users ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users can view own profile" ON public.users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.users
    FOR UPDATE USING (auth.uid() = id);

-- Contacts policies
CREATE POLICY "Users can manage own contacts" ON public.contacts
    FOR ALL USING (auth.uid() = user_id);

-- SOS Alerts policies
CREATE POLICY "Users can view own alerts" ON public.sos_alerts
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create own alerts" ON public.sos_alerts
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own alerts" ON public.sos_alerts
    FOR UPDATE USING (auth.uid() = user_id);

-- SOS Locations policies
CREATE POLICY "Users can view locations for own alerts" ON public.sos_locations
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.sos_alerts
            WHERE sos_alerts.id = sos_locations.sos_alert_id
            AND sos_alerts.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert locations for own alerts" ON public.sos_locations
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.sos_alerts
            WHERE sos_alerts.id = sos_locations.sos_alert_id
            AND sos_alerts.user_id = auth.uid()
        )
    );

-- SOS Responders policies
CREATE POLICY "Users can view responders for own alerts" ON public.sos_responders
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.sos_alerts
            WHERE sos_alerts.id = sos_responders.sos_alert_id
            AND sos_alerts.user_id = auth.uid()
        )
    );

-- Responders can update their own status
CREATE POLICY "Responders can update own status" ON public.sos_responders
    FOR UPDATE USING (
        contact_id IN (
            SELECT id FROM public.contacts
            WHERE user_id = auth.uid()
        )
    );

-- Incidents policies
CREATE POLICY "Anyone can view active incidents" ON public.incidents
    FOR SELECT USING (status = 'active');

CREATE POLICY "Users can view incidents they are part of" ON public.incidents
    FOR SELECT USING (
        id IN (
            SELECT incident_id FROM public.incident_users
            WHERE user_id = auth.uid()
        )
    );

-- Incident Users policies
CREATE POLICY "Users can view incident users for incidents they are part of" ON public.incident_users
    FOR SELECT USING (
        incident_id IN (
            SELECT incident_id FROM public.incident_users
            WHERE user_id = auth.uid()
        )
    );

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_contacts_updated_at BEFORE UPDATE ON public.contacts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sos_alerts_updated_at BEFORE UPDATE ON public.sos_alerts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sos_responders_updated_at BEFORE UPDATE ON public.sos_responders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_incidents_updated_at BEFORE UPDATE ON public.incidents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_incident_users_updated_at BEFORE UPDATE ON public.incident_users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to handle new user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, phone_number, name, email, is_responder, is_verified)
    VALUES (
        NEW.id,
        NEW.phone,
        NEW.raw_user_meta_data->>'name',
        NEW.email,
        COALESCE((NEW.raw_user_meta_data->>'is_responder')::boolean, FALSE),
        COALESCE((NEW.raw_user_meta_data->>'is_verified')::boolean, FALSE)
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for new user signup
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
