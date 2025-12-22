# TuneRounds Implementation Plan

This plan follows the phased approach from the project spec, broken down into implementable steps.

---

## Phase 0: Project Setup

### 0.1 Initialize Rails Application
- Create new Rails 8 application with PostgreSQL
- Command: `rails new tunerounds -d postgresql --css tailwind`
- Configure database.yml for development/test/production
- Run `rails db:create`

### 0.2 Install Core Dependencies
Add to Gemfile:
```ruby
# Authentication
gem 'bcrypt'

# Background jobs
gem 'sidekiq'

# Authorization
gem 'pundit'

# Rate limiting
gem 'rack-attack'

# URL metadata extraction
gem 'yt', '~> 0.33'  # YouTube API
gem 'nokogiri'       # HTML parsing for Bandcamp/SoundCloud

# Audio metadata
gem 'taglib-ruby'

# View components
gem 'view_component'
```

### 0.3 Configure Active Storage
- Run `rails active_storage:install`
- Configure for local storage initially (S3 can be added later)
- Set up validations for file types and sizes

### 0.4 Configure Sidekiq
- Create `config/sidekiq.yml` with queues (default, mailers, metadata)
- Add Sidekiq routes to config/routes.rb (admin-protected)
- Configure Active Job to use Sidekiq adapter

### 0.5 Set Up Tailwind CSS
- Tailwind comes with Rails 8 by default with `--css tailwind`
- Create base layout with responsive navigation
- Set up color palette and typography scale

---

## Phase 1: Core MVP

### 1.1 User Authentication

#### 1.1.1 User Model & Database
- Generate User model migration:
  - `email:string:uniq`
  - `password_digest:string`
  - `display_name:string`
  - `verified_at:datetime`
  - `verification_token:string`
  - `password_reset_token:string`
  - `password_reset_sent_at:datetime`
- Add database indexes for email, verification_token, password_reset_token
- Implement `has_secure_password`
- Add validations (email format, uniqueness, display_name presence)

#### 1.1.2 Sessions Controller
- `SessionsController` with new, create, destroy actions
- Secure session management with signed cookies
- "Remember me" functionality (optional)
- Login form view with Tailwind styling

#### 1.1.3 Registrations Controller
- `RegistrationsController` with new, create actions
- Registration form with email, password, password_confirmation, display_name
- Generate verification token on create
- Send verification email via `UserMailer`

#### 1.1.4 Email Verification
- `VerificationsController` with show action
- Token-based email verification link
- Update `verified_at` on successful verification
- Resend verification email action

#### 1.1.5 Password Reset
- `PasswordResetsController` with new, create, edit, update
- Generate time-limited reset token
- Send reset email with secure link
- Reset token expires after 2 hours

#### 1.1.6 Authentication Helpers
- `Current` class for current user context
- `authenticate_user!` before_action
- `current_user` helper method
- `user_signed_in?` helper

#### 1.1.7 User Mailer
- Welcome email
- Email verification email
- Password reset email
- Configure Action Mailer for development (letter_opener or similar)

### 1.2 League Management

#### 1.2.1 League Model & Database
- Generate League model migration:
  - `name:string`
  - `description:text`
  - `admin_id:references` (foreign key to users)
  - `privacy:integer` (enum: public, private, invite_only)
  - `max_participants:integer`
  - `points_config:jsonb` (default point values)
  - `invite_code:string:uniq`
  - `allow_late_submissions:boolean`
- Add indexes and foreign key constraints
- Generate unique invite codes on create

#### 1.2.2 LeagueMember Model
- Generate LeagueMember join model:
  - `league_id:references`
  - `user_id:references`
  - `joined_at:datetime`
  - `status:integer` (enum: pending, active, removed)
- Unique index on [league_id, user_id]

#### 1.2.3 League Controller
- `LeaguesController` with full CRUD
- Index: Show user's leagues + public leagues
- Show: League dashboard with rounds, members, leaderboard
- New/Create: Form with all settings
- Edit/Update: Admin-only
- Authorization with Pundit policies

#### 1.2.4 League Membership
- Join via invite code (public route)
- Join via email invitation (with token)
- Leave league functionality
- Admin can remove members
- `LeagueMembersController` for membership actions

#### 1.2.5 League Invitations
- `LeagueInvitationsController`
- Generate shareable invite link
- Email invitation with LeagueMailer
- Accept invitation flow

#### 1.2.6 League Views
- League index (grid/list of user's leagues)
- League show (dashboard with tabs: Rounds, Members, Leaderboard, Settings)
- League form (create/edit)
- Member list with admin controls
- Invite interface

### 1.3 Round System

#### 1.3.1 Round Model & Database
- Generate Round model migration:
  - `league_id:references`
  - `round_number:integer`
  - `theme:string`
  - `theme_description:text`
  - `submission_start:datetime`
  - `submission_end:datetime`
  - `voting_start:datetime`
  - `voting_end:datetime`
  - `status:integer` (enum: upcoming, submission_open, voting_open, completed)
- Index on [league_id, round_number]
- Validations for date ordering

#### 1.3.2 Round Status Management
- Status transitions based on current time
- Background job or on-demand calculation
- `Round#current_phase` method
- Scopes for filtering by status

#### 1.3.3 Rounds Controller
- `RoundsController` nested under leagues
- Index: List all rounds in a league
- Show: Round detail with phase-appropriate content
- New/Create: Admin-only round creation
- Edit/Update: Admin-only (with restrictions based on phase)

#### 1.3.4 Round Views
- Round list within league
- Round detail page with:
  - Phase indicator (submission/voting/results)
  - Countdown timer (Stimulus controller)
  - Content based on current phase
- Round creation form with datetime pickers

### 1.4 Song Submission System

#### 1.4.1 Submission Model & Database
- Generate Submission model migration:
  - `round_id:references`
  - `user_id:references`
  - `song_url:string`
  - `source_type:integer` (enum: youtube, bandcamp, soundcloud, upload, other_url)
  - `title:string`
  - `artist:string`
  - `album:string`
  - `album_art_url:string`
  - `personal_note:text`
  - `submitted_at:datetime`
  - `metadata:jsonb`
- Unique index on [round_id, user_id] (one submission per user per round)
- Active Storage attachment for audio_file
- Active Storage attachment for album_art (uploaded)

#### 1.4.2 Submissions Controller
- `SubmissionsController` nested under rounds
- New/Create: Submit song during submission phase
- Show: View submission (after results revealed)
- Edit/Update: Modify during submission phase
- Destroy: Remove submission during submission phase
- Authorization: only own submission, only during submission phase

#### 1.4.3 YouTube URL Handling (Phase 1 focus)
- Extract video ID from various YouTube URL formats
- Use `yt` gem or YouTube oEmbed API for metadata
- Extract: title, channel name, thumbnail URL, duration
- Store in metadata jsonb field

#### 1.4.4 File Upload Handling
- Active Storage direct upload configuration
- File type validation (mp3, m4a, wav, flac)
- File size limit (25MB)
- Stimulus controller for drag-and-drop upload
- Progress bar during upload

#### 1.4.5 Metadata Extraction Job
- `ExtractMetadataJob` background job
- Called after submission create
- Updates submission with extracted metadata
- Broadcasts update via Turbo Streams

#### 1.4.6 Submission Views
- Submission form (Turbo Frame for inline/modal)
- URL input with auto-detection
- File upload with drag-and-drop
- Metadata preview/edit form
- Personal note field

### 1.5 Playlist & Playback

#### 1.5.1 Anonymous Playlist Generation
- Generate shuffled order for round submissions
- Store shuffle order (or generate deterministically with seed)
- Hide submitter identity during voting phase

#### 1.5.2 Playlist View
- List all submissions in shuffled order
- Show: title, artist, embedded player
- No submitter names during voting
- Visual indicator for "now playing"

#### 1.5.3 YouTube Embed Player
- Embed YouTube iframe player
- Stimulus controller for playback management
- Track which songs have been played

#### 1.5.4 Audio File Player
- Custom HTML5 audio player
- Stimulus `audio-player-controller`
- Play/pause, progress bar, volume
- Track playback progress

#### 1.5.5 Playlist Navigation
- Previous/Next track buttons
- Auto-advance to next track
- Keyboard shortcuts (optional)

### 1.6 Voting System

#### 1.6.1 Vote Model & Database
- Generate Vote model migration:
  - `round_id:references`
  - `user_id:references`
  - `submitted_at:datetime`
- Unique index on [round_id, user_id]

#### 1.6.2 VoteDetail Model & Database
- Generate VoteDetail migration:
  - `vote_id:references`
  - `submission_id:references`
  - `points:integer`
  - `rank:integer`
- Index on vote_id
- Validation: can't vote for own submission

#### 1.6.3 Votes Controller
- `VotesController` nested under rounds
- New: Show voting form with all submissions
- Create/Update: Save votes
- Only during voting phase
- Only for league members with submissions (or all members, configurable)

#### 1.6.4 Voting Interface
- Display all submissions (anonymous)
- Points allocation system (default Phase 1)
- Show total points available
- Prevent voting for own submission
- Stimulus controller for client-side validation
- Submit button with confirmation

#### 1.6.5 Vote Validation
- Total points must match allowed allocation
- Cannot vote for self
- Must be during voting phase
- Must be league member

### 1.7 Results & Leaderboard

#### 1.7.1 Results Calculation
- `CalculateResultsJob` background job
- Sum points per submission
- Rank submissions by total points
- Award league points based on points_config
- Store results (or calculate on-demand)

#### 1.7.2 Round Results View
- Reveal submitter for each song
- Display vote totals and placement
- Highlight round winner
- Show personal notes
- Link to original song source

#### 1.7.3 League Leaderboard
- Aggregate points across all completed rounds
- Display standings table
- Show per-round breakdown
- Highlight current leader
- Sort by total points (with tie-breakers)

#### 1.7.4 Results Controller Actions
- Results view for completed rounds
- Leaderboard view for league

### 1.8 Email Notifications

#### 1.8.1 RoundMailer
- `submission_open` notification
- `voting_open` notification
- `results_available` notification
- Include round theme and deadlines
- Link directly to round page

#### 1.8.2 LeagueMailer
- League invitation email
- New member joined notification (to admin)

#### 1.8.3 Notification Jobs
- `SendRoundNotificationJob`
- Triggered by status change or scheduled
- Send to all league members

### 1.9 Authorization (Pundit)

#### 1.9.1 Policy Classes
- `LeaguePolicy` - who can view, edit, manage members
- `RoundPolicy` - who can create rounds, view content by phase
- `SubmissionPolicy` - who can submit, edit, view
- `VotePolicy` - who can vote, view votes

#### 1.9.2 Authorization Checks
- Add `authorize` calls to all controller actions
- Scope queries with policy scopes

---

## Phase 2: Enhanced Experience

### 2.1 Additional URL Sources

#### 2.1.1 Bandcamp URL Handler
- Parse Bandcamp track URLs
- Extract metadata via page scraping (Nokogiri)
- Extract: track title, artist, album, album art URL
- Embed Bandcamp player

#### 2.1.2 SoundCloud URL Handler
- Parse SoundCloud track URLs
- Use SoundCloud oEmbed API
- Extract: title, artist/username, artwork
- Embed SoundCloud player

#### 2.1.3 Generic URL Handler
- Accept any URL
- Manual metadata entry required
- Store URL for external linking
- No embedded playback

### 2.2 Real-time Updates (Turbo Streams)

#### 2.2.1 Submission Broadcasts
- Broadcast new submission to league members
- Update submission count in real-time
- Use Action Cable with Turbo Streams

#### 2.2.2 Comment Broadcasts
- Broadcast new comments
- Real-time threaded discussions

#### 2.2.3 Phase Transition Updates
- Broadcast when round phase changes
- Update UI without page refresh

### 2.3 Comments & Discussions

#### 2.3.1 Comment Model & Database
- Generate Comment model migration:
  - `submission_id:references`
  - `user_id:references`
  - `body:text`
  - `parent_comment_id:references` (self-referential for threads)
- Indexes for submission_id and parent_comment_id

#### 2.3.2 Comments Controller
- `CommentsController` nested under submissions
- Create: Add comment
- Destroy: Delete own comment
- Turbo Stream responses

#### 2.3.3 Comment Views
- Comment list on submission
- Threaded replies display
- Comment form (Turbo Frame)
- Real-time updates

### 2.4 User Profiles

#### 2.4.1 Profile Controller
- `ProfilesController` or extend `UsersController`
- Show: Public profile page
- Edit: Update own profile

#### 2.4.2 Avatar Upload
- Active Storage for avatar
- Image validation (type, size)
- Default avatar (initials or placeholder)
- Resize/crop for consistent display

#### 2.4.3 Profile Views
- Profile page with:
  - Display name and avatar
  - Leagues joined
  - Submission history
  - Win statistics

### 2.5 Statistics & Analytics

#### 2.5.1 League Statistics
- Most-voted songs
- Participation rates
- Round-by-round breakdown

#### 2.5.2 User Statistics
- Total wins
- Average placement
- Participation streak

#### 2.5.3 Statistics Views
- Stats tab on league page
- Stats section on profile

### 2.6 Advanced Voting Options

#### 2.6.1 Ranking-based Voting
- Alternative to points: rank your top N
- Convert ranks to points automatically
- UI for drag-and-drop ranking

---

## Phase 3: Polish

### 3.1 Enhanced Audio Player

#### 3.1.1 Playlist Player Component
- Persistent player across page navigation
- Queue management
- Shuffle within queue

#### 3.1.2 Playback Tracking
- Track which songs user has listened to
- Minimum listen percentage before voting (optional)
- Visual indicators

### 3.2 Mobile Responsive Design

#### 3.2.1 Mobile Navigation
- Hamburger menu for mobile
- Bottom navigation bar (optional)
- Touch-friendly interactions

#### 3.2.2 Mobile Player
- Optimized player controls for touch
- Full-screen playback mode

### 3.3 Vote Draft Saving

#### 3.3.1 Draft Storage
- Save draft votes to database or localStorage
- Auto-save on point assignment
- Clear draft on submit

### 3.4 Performance Optimizations

#### 3.4.1 Database Optimization
- Add missing indexes
- Eager loading for N+1 queries
- Counter caches where appropriate

#### 3.4.2 Caching
- Fragment caching for expensive views
- Russian doll caching for nested content

#### 3.4.3 Asset Optimization
- Lazy loading for images
- Optimized Turbo Frame loading

---

## Implementation Order Summary

For building Phase 1 (Core MVP), implement in this order:

1. **Project Setup** (0.1-0.5)
2. **User Model & Authentication** (1.1.1-1.1.7)
3. **League Model & Basic CRUD** (1.2.1-1.2.6)
4. **Round Model & CRUD** (1.3.1-1.3.4)
5. **Submission Model & YouTube Support** (1.4.1-1.4.6)
6. **Basic Playlist View** (1.5.1-1.5.3)
7. **File Upload Support** (1.4.4, 1.5.4)
8. **Voting System** (1.6.1-1.6.5)
9. **Results & Leaderboard** (1.7.1-1.7.4)
10. **Email Notifications** (1.8.1-1.8.3)
11. **Authorization Polish** (1.9.1-1.9.2)

Each numbered step can be implemented as a discrete task, with tests written alongside the implementation.

---

## Testing Strategy

### Unit Tests (Models)
- Validations
- Associations
- Instance methods
- Scopes

### Integration Tests (Controllers)
- Happy path flows
- Authorization checks
- Edge cases

### System Tests
- End-to-end user flows
- JavaScript interactions

### Fixtures/Factories
- Use FactoryBot for test data
- Create comprehensive fixtures for:
  - Users (admin, member, non-member)
  - Leagues (public, private, invite-only)
  - Rounds (each phase)
  - Submissions (each source type)
  - Votes
