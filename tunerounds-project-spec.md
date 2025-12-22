# **App Name: TuneRounds**

## Project Overview

Build a web application called **TuneRounds** - a music discovery and competition platform similar to Music League, but platform-independent and not reliant on Spotify. Users create leagues with friends, submit songs for themed rounds, vote on submissions, and discover new music together.

---

## Core Features

### 1. Authentication System
- **Email/password signup and login** (no OAuth requirements)
- Password reset functionality via email
- Email verification for new accounts
- Session management with secure tokens
- User profile with customizable display name and optional avatar

### 2. League Management

**Creating a League:**
- League creator becomes the admin
- Set league name and optional description
- Configure number of rounds
- Set league privacy (public/private/invite-only)
- Invite members via email or shareable invite link

**League Settings (admin-controlled):**
- Submission deadline for each round
- Voting deadline for each round
- Points system configuration (e.g., 1st place = 10 pts, 2nd = 7 pts, etc.)
- Maximum number of participants
- Allow/disallow late submissions

### 3. Round System

**Round Creation (by league admin):**
- Set a theme/prompt for the round (e.g., "Best song from the 90s", "Songs about rain", "Your favorite driving song")
- Optional theme description with more context
- Submission window (start and end dates/times)
- Voting window (start and end dates/times)

**Round Phases:**
1. **Submission Phase** - Members submit their song choices
2. **Voting Phase** - Anonymous playlist created, members vote
3. **Results Phase** - Reveal who submitted what, display scores and comments

### 4. Song Submission System

**Multiple Song Sources:**
- **YouTube URL** - Extract metadata (title, artist, thumbnail)
- **Bandcamp URL** - Extract metadata
- **SoundCloud URL** - Extract metadata  
- **Direct file upload** - Support MP3, M4A, WAV, FLAC (max 25MB)
  - User must provide: song title, artist name, album (optional)
  - Optional: album art upload
- **Any public URL** - Generic link option with manual metadata entry

**Submission Interface:**
- Paste URL or upload file
- Auto-populate metadata when possible
- Manual override for all metadata fields
- Optional: Add personal note about why you chose this song (visible after voting)
- Preview player to confirm correct song before submitting

### 5. Playlist & Playback

**Playlist Creation:**
- System automatically creates an anonymous, shuffled playlist for each round
- All submissions appear in random order (no identification of who submitted what)
- Each song shows: title, artist, embedded player
- Support for multiple source types in same playlist

**Player Features:**
- Embedded players for YouTube, Bandcamp, SoundCloud
- Custom audio player for uploaded files
- Progress tracking
- Volume control
- Playlist navigation (previous/next track)

### 6. Voting System

**Voting Mechanics:**
- Rank your top songs OR assign points to each song
- Can't vote for your own submission
- Optional: Require listening to X% of each song before voting
- Comment on individual songs (optional)
- Save draft votes before final submission

**Voting Display:**
- Show remaining time to vote
- Visual indicator of which songs you've listened to
- Mark your vote as submitted when complete

### 7. Results & Leaderboard

**Round Results:**
- Reveal who submitted each song
- Display vote counts and points awarded
- Show comments on each song
- Highlight round winner
- Link to original source of each song

**League Leaderboard:**
- Overall standings across all completed rounds
- Points accumulated per round
- Individual round winners highlighted
- Option to filter by specific rounds

**Statistics:**
- Most-voted songs
- Participation rate per member
- Genre distribution (if metadata available)
- "MVP" indicators (most wins, most consistent, etc.)

### 8. Social Features

**Comments & Discussion:**
- Comment on individual song submissions
- Reply to comments (threaded discussions)
- Like/react to comments
- League-wide chat/discussion board

**User Profiles:**
- View other members' submission history
- See their favorite genres
- Past round performances

---

## Technical Requirements

### Technology Stack
- **Backend Framework:** Ruby on Rails (latest stable version)
- **Database:** PostgreSQL
- **Frontend:** Rails views with ERB templates
- **Real-time Updates:** Hotwire (Turbo + Stimulus)
- **File Storage:** Active Storage with S3 or compatible service
- **Background Jobs:** Sidekiq for async processing
- **Email:** Action Mailer with SendGrid, AWS SES, or similar

### Frontend Approach
- Server-rendered HTML with ERB templates
- Hotwire for dynamic interactions without full page reloads:
  - **Turbo Frames** for in-place updates (voting forms, comment sections)
  - **Turbo Streams** for real-time updates (new submissions, live voting counts)
  - **Stimulus** controllers for interactive elements (audio players, form validation, drag-and-drop)
- ViewComponent or Phlex for reusable UI components
- Tailwind CSS or Bootstrap for styling
- Minimal custom JavaScript where needed

### Key Rails Patterns
- RESTful resource routing
- Strong parameters for mass assignment protection
- ActiveRecord validations and callbacks
- Concerns for shared model behavior
- Service objects for complex business logic (e.g., metadata extraction, vote calculation)
- Before actions for authentication and authorization

### Audio Processing
- Use gems/libraries for metadata extraction:
  - `taglib-ruby` or `ruby-audio` for uploaded audio files
  - `yt` gem for YouTube metadata
  - HTTP requests for Bandcamp/SoundCloud metadata
- Background jobs (Sidekiq) for processing uploads and extracting metadata
- Active Storage for file uploads with validations
- Thumbnail generation from album art
- Audio format validation

### Database Schema

**users:**
```ruby
id, email, password_digest, display_name, avatar (Active Storage), 
created_at, updated_at, verified_at, verification_token
```

**leagues:**
```ruby
id, name, description, admin_id (references users), privacy, 
max_participants, points_config (jsonb), created_at, updated_at, 
invite_code
```

**league_members:**
```ruby
id, league_id (references leagues), user_id (references users), 
joined_at, status
```

**rounds:**
```ruby
id, league_id (references leagues), round_number, theme, 
theme_description (text), submission_start (datetime), 
submission_end (datetime), voting_start (datetime), 
voting_end (datetime), status, created_at, updated_at
```

**submissions:**
```ruby
id, round_id (references rounds), user_id (references users), 
song_url, source_type, title, artist, album, album_art_url, 
audio_file (Active Storage), personal_note (text), 
submitted_at, metadata (jsonb)
```

**votes:**
```ruby
id, round_id (references rounds), user_id (references users), 
submitted_at, created_at, updated_at
```

**vote_details:**
```ruby
id, vote_id (references votes), submission_id (references submissions), 
points, rank, created_at, updated_at
```

**comments:**
```ruby
id, submission_id (references submissions), user_id (references users), 
text, parent_comment_id (references comments), created_at, updated_at
```

### Models and Associations

**User:**
- has_many :created_leagues (class_name: 'League', foreign_key: 'admin_id')
- has_many :league_members
- has_many :leagues, through: :league_members
- has_many :submissions
- has_many :votes
- has_many :comments
- has_one_attached :avatar
- has_secure_password (bcrypt)

**League:**
- belongs_to :admin (class_name: 'User')
- has_many :league_members
- has_many :users, through: :league_members
- has_many :rounds

**Round:**
- belongs_to :league
- has_many :submissions
- has_many :votes
- enum status: [:upcoming, :submission_open, :voting_open, :completed]

**Submission:**
- belongs_to :round
- belongs_to :user
- has_many :vote_details
- has_many :comments
- has_one_attached :audio_file
- enum source_type: [:youtube, :bandcamp, :soundcloud, :upload, :other_url]

**Vote:**
- belongs_to :round
- belongs_to :user
- has_many :vote_details

**VoteDetail:**
- belongs_to :vote
- belongs_to :submission

**Comment:**
- belongs_to :submission
- belongs_to :user
- belongs_to :parent_comment (class_name: 'Comment', optional: true)
- has_many :replies (class_name: 'Comment', foreign_key: 'parent_comment_id')

### Hotwire Implementation Details

**Turbo Frames:**
- Submission form (lazy-loaded modal or inline)
- Voting interface (update without page reload)
- Comment sections (load/post comments inline)
- Profile editing (inline form)

**Turbo Streams:**
- Broadcast new submissions to league members
- Real-time vote count updates (if showing partial results)
- New comment notifications
- Round phase transitions (submission → voting → results)

**Stimulus Controllers:**
- `audio-player-controller.js` - Custom player for uploaded files
- `vote-form-controller.js` - Client-side vote validation and draft saving
- `countdown-controller.js` - Display time remaining for deadlines
- `file-upload-controller.js` - Drag-and-drop, progress bars
- `url-preview-controller.js` - Fetch and display URL metadata

### Background Jobs (Sidekiq)

**Jobs:**
- `ExtractMetadataJob` - Pull metadata from URLs/files after submission
- `ProcessAudioFileJob` - Validate, convert formats if needed
- `SendRoundNotificationJob` - Email users when phases change
- `CalculateResultsJob` - Compute scores when voting closes
- `GeneratePlaylistJob` - Create shuffled anonymous playlist

### Security
- Devise or custom authentication with bcrypt
- Pundit or CanCanCan for authorization
- SQL injection prevention (ActiveRecord parameterization)
- XSS protection (Rails default escaping)
- CSRF tokens (Rails default)
- Rate limiting with rack-attack gem
- File upload validation (content type, size, virus scanning)
- Secure session management with encrypted cookies
- Strong parameters for all controller actions

### Mailers
- `UserMailer` - Welcome email, email verification, password reset
- `RoundMailer` - Notifications for phase changes (submission open, voting open, results available)
- `LeagueMailer` - Invitations to join league

---

## User Flow Examples

### Creating a League
1. User clicks "Create League" button
2. Fills in league name, description, settings in form
3. Form submits via Turbo to create league
4. Redirects to league page with success message
5. Admin generates invite link and/or sends email invitations
6. Creates first round with theme and deadlines
7. When submission window opens, league members receive email notification

### Participating in a Round
1. User receives email notification that submission window is open
2. Clicks link, navigates to round page
3. Clicks "Submit Song" button (opens Turbo Frame modal or inline form)
4. Pastes YouTube URL or uploads audio file via drag-and-drop
5. Stimulus controller shows preview, system extracts metadata in background
6. User confirms or edits metadata, adds optional personal note
7. Submits form (Turbo Stream broadcasts update to other users viewing the round)
8. When voting opens, user visits anonymous playlist page
9. Listens to songs with custom player (Stimulus controller manages playback)
10. Fills out voting form (rank songs or assign points)
11. Votes submitted via Turbo, receives confirmation
12. When results publish, Turbo Stream updates page to reveal who submitted what
13. User views leaderboard, reads comments, leaves their own

---

## Development Phases

### Phase 1: Core MVP
1. User authentication (signup, login, email verification)
2. League creation and member management
3. Basic round creation (submission + voting windows)
4. Song submission (YouTube URLs + file uploads only)
5. Simple voting system (assign points)
6. Results display with leaderboard
7. Basic email notifications

### Phase 2: Enhanced Experience
1. Additional URL sources (Bandcamp, SoundCloud)
2. Real-time updates with Turbo Streams
3. Comments and discussions
4. Advanced voting options (ranking)
5. User profiles
6. Statistics and analytics

### Phase 3: Polish
1. Improved audio player with playlist features
2. Better mobile responsive design
3. Draft saving for votes
4. Metadata extraction improvements
5. Performance optimizations

---

## Nice-to-Have Features (Future)

- Mobile apps (iOS/Android)
- Spotify/Apple Music integration as additional sources
- Playlist export functionality
- Advanced stats and analytics
- Badges and achievements
- Theme suggestions/templates
- Integration with last.fm for scrobbling
- Multi-language support
- Dark mode
- Accessibility features (WCAG compliance)
- Public league discovery (browse and join public leagues)

---

## Design Considerations

- Clean, modern UI emphasizing album artwork and visual appeal
- Clear indication of current phase (submission/voting/results) with countdown timers
- Mobile-responsive design (mobile-first approach)
- Smooth animations with Turbo transitions
- Loading states for async operations (Turbo Frame placeholders)
- Helpful error messages with flash notifications
- Accessible forms with proper labels and ARIA attributes
- Consistent navigation and layout across all pages

---

This prompt provides a comprehensive blueprint for building TuneRounds as a Rails application. The AI agent should implement Phase 1 features first (authentication, league creation, submissions, voting, results) before adding Phase 2 and 3 enhancements. The use of Hotwire keeps the application modern and interactive while staying within the Rails ecosystem.
