# HackIgnite_PS04.pdf
pages: 2
note: pages marked 'see pNNN.png' hold graphics saved as images in this folder; their text follows the marker.

--- p.1 ---

MOBILE APPLICATION | ADVANCED | PUBLIC SAFETY & REAL-TIME COORDINATION

PS04 | Personal Emergency SOS & Trusted
Responder Coordination App

 12-13 December 2026 - JCET, Hubballi - Team size: 3-4

 01 BACKGROUND & RATIONALE

 During personal safety emergencies, individuals rarely have time to place multiple phone calls or
 repeatedly share changing locations. Static location pins quickly become outdated if a person is
 moving, and unacknowledged alerts can delay critical assistance.

 02 PROBLEM STATEMENT

 Build a mobile-first emergency coordination prototype that triggers instant simulated distress alerts,
 streams live or simulated GPS location and battery updates to authorized trusted contacts, tracks
 responder acknowledgment, and automatically escalates unanswered alerts after a configured
 timeout.

 03 MUST-HAVE FEATURES (MANDATORY)

 01. Trusted Contact Setup & Safe SOS Trigger: Configure primary and secondary trusted
 contacts; provide a prominent one-tap SOS trigger with a 5-second accidental-cancellation countdown.

 02. Continuous Location & Telemetry Sharing: Broadcast live or simulated GPS coordinates,
 movement trajectory, and device battery percentage exclusively to authorized responders while
 active.

 03. Responder Acknowledgment & ETA Tracking: Allow contacts or responder accounts to update
 status (Acknowledged, En Route, Resolved) with live distance/ETA visibility for the user.

 04. Timer-Driven Escalation & Access Controls: Automatically escalate the alert to secondary
 contacts if unacknowledged within a configured window, and provide clear resolution and stop-sharing
 controls.

 05. Multi-User SOS Detection & Location-Based Alert Coordination: Handle simultaneous
 simulated SOS alerts from multiple users in the same or nearby area. Identify potentially related alerts
 using proximity and timestamps, and group them into a common incident where appropriate. Display
 individual user locations and a representative incident location; share relevant locations only with
 authorized trusted responders. Avoid redundant notifications without suppressing individual SOS
 requests, and track each user's acknowledgment and resolution status independently.

HACKIGNITE 1.0 / PS04 / PARTICIPANT BRIEF PAGE 1
--- p.2 ---

PS04 / IMPLEMENTATION & EVALUATION

 04 OPTIONAL EXTENSIONS

 - Simulated offline SMS fallback payload containing last-known GPS coordinates and a map link when
 mobile data drops.

 - Opt-in safe-journey check-in timer that automatically triggers an SOS alert if the user fails to confirm
 arrival on time.

 05 SUGGESTED ARCHITECTURE & DATA

 Flutter or React Native; Firebase, Supabase, or WebSocket backend; background location services and
 timer workers. Use simulated GPS movement traces and test responder accounts; do not contact real
 emergency services.

 06 24-HOUR MVP & PRODUCTION VISION

 Demonstrate SOS trigger and cancellation, live coordinate streaming between user and responder
 views, responder acknowledgment, timeout escalation to a secondary contact, and session
 termination. Future vision: verified campus/community security dispatch.

 07 EVALUATION CRITERIA

 Alert dispatch & cancellation reliability 25%

 acknowledgment & timeout escalation correctness 30%

 live location update consistency 20%

 privacy & access controls 15%

 mobile usability 10%

 08 COMMON COMPETITION RULES & AI/ML POLICY

 Track Selection: Teams must select one problem statement only. Must-Have Features define the core 24-hour
 MVP; Advanced / Bonus Features are optional extensions for additional depth.
 Datasets & Testing: Teams must source public data or create synthetic datasets; no datasets or databases
 are supplied. Judges will evaluate standard demonstrations and unseen test scenarios.

 Simulation Boundaries: Paid external integrations, live mailbox connections, live emergency dispatch, or real
 financial payment gateways are not required. Emergency, routing, and messaging workflows must be safely
 simulated.

 AI/ML Usage Policy: AI and Machine Learning are permitted technologies within Web and Mobile Development.
 Evaluation prioritizes end-to-end functionality, algorithmic correctness, data integrity, and practical usability
 rather than API integration alone.

HACKIGNITE 1.0 / PS04 / PARTICIPANT BRIEF PAGE 2
