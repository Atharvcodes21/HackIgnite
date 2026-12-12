# Supabase Configuration for SOS Guardian App

## Project Setup

1. Create a new Supabase project at https://supabase.com
2. Run the migration in `supabase/migrations/20241212000000_initial_schema.sql`
3. Configure the following in your Supabase dashboard:

### Authentication Settings
- Enable Phone Authentication
- Set OTP expiry to 600 seconds (10 minutes)
- Enable "Confirm phone" for production

### Database Settings
- Enable Row Level Security (RLS) - already configured in migration
- Enable Realtime for tables: sos_alerts, sos_locations, sos_responders, incidents, incident_users

### Storage
- Create bucket for profile images (optional)

## Environment Variables

Create a `.env` file in the project root with:

```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

Or pass them during build:
```bash
flutter build apk --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Free Tier Limits

Supabase Free Tier includes:
- 500MB Database
- 1GB File Storage
- 50,000 Monthly Active Users
- 2M Realtime messages/month
- 500MB Realtime bandwidth/month
- 2 Edge Functions

This is sufficient for the hackathon demo.

## Realtime Configuration

For real-time updates, ensure these tables have Realtime enabled:
- sos_alerts
- sos_locations
- sos_responders
- incidents
- incident_users

In Supabase Dashboard > Replication > Enable for each table.

## Edge Functions (Optional)

For production, consider adding Edge Functions for:
- Incident detection/grouping algorithm
- Escalation timer management
- Push notification triggers
- SMS fallback via Twilio/Vonage

## Testing

1. Create test users via Supabase Auth dashboard
2. Add contacts for each user
3. Trigger SOS from one device
4. Verify real-time updates on responder device
5. Test acknowledgment, en-route, resolved flows
6. Test escalation timer
7. Test multi-user incident grouping
