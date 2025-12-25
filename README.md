# TuneRounds

A Music League-style web application for discovering and sharing music with friends. Create themed rounds, submit songs, vote on submissions, and compete on leaderboards!

## About

TuneRounds is a social music discovery platform where groups of friends can:

- **Create Leagues** - Organize music competitions with your friends
- **Themed Rounds** - Submit songs based on creative themes (e.g., "Best song from the 90s", "Perfect summer jam")
- **Vote & Discover** - Listen to everyone's submissions and vote for your favorites
- **Compete** - Earn points based on your rankings and climb the league leaderboard
- **Share Music** - Discover new music through your friends' diverse tastes

Each round has distinct submission and voting phases, with results revealed after voting ends. Points are awarded based on placement, creating friendly competition while expanding everyone's musical horizons.

## Features

- **User Authentication** - Email/password registration with email verification
- **League Management** - Create public, private, or invite-only leagues
- **Round System** - Time-based submission and voting phases
- **Multi-Source Support** - Submit songs from YouTube, upload files, or link to other platforms
- **Voting System** - Point-based voting (0-10 points per song)
- **Results & Leaderboards** - Automatic scoring and cumulative league standings
- **Responsive Design** - Clean, modern UI built with Tailwind CSS

## Tech Stack

- **Ruby** 3.2.2
- **Rails** 8.0.4
- **PostgreSQL** - Database
- **Tailwind CSS** - Styling
- **Hotwire** (Turbo + Stimulus) - Interactive features
- **Pundit** - Authorization
- **Active Storage** - File uploads

## Prerequisites

- Ruby 3.2.2 or higher
- PostgreSQL
- Bundler gem

## Local Setup

### 1. Clone the repository

```bash
git clone <repository-url>
cd tunerounds
```

### 2. Install dependencies

```bash
bundle install
```

### 3. Database setup

Create and migrate the database:

```bash
rails db:create
rails db:migrate
```

### 4. Start the server

```bash
rails server
```

Visit `http://localhost:3000` in your browser.

## Usage

### Getting Started

1. **Sign Up** - Create an account with email verification
2. **Create or Join a League** - Start your own league or join via invite link
3. **Create a Round** (League Admin) - Set a theme and submission/voting dates
4. **Submit a Song** - Choose a song that fits the theme during the submission phase
5. **Vote** - Rate all submissions (except your own) during the voting phase
6. **View Results** - See rankings and earn league points when voting ends

### League Roles

- **Admin** - League creator, can create/edit rounds
- **Member** - Can submit songs and vote in rounds

### Point System

Default league points awarded per round:
- 1st place: 10 points
- 2nd place: 7 points
- 3rd place: 5 points
- 4th place: 3 points
- 5th place: 1 point

Rankings are determined by total vote points, with ties broken by number of votes received.

## Development

### Running Tests

```bash
rails test
```

### Database Console

```bash
rails dbconsole
```

### Rails Console

```bash
rails console
```

## Configuration

### Email (Optional)

To enable email verification and password reset emails, configure your mail server settings in `config/environments/development.rb`:

```ruby
config.action_mailer.delivery_method = :smtp
config.action_mailer.smtp_settings = {
  address: 'smtp.example.com',
  port: 587,
  user_name: ENV['SMTP_USERNAME'],
  password: ENV['SMTP_PASSWORD'],
  authentication: 'plain',
  enable_starttls_auto: true
}
```

## Project Structure

```
app/
├── controllers/     # Request handling
├── models/          # Data models and business logic
├── views/           # HTML templates
├── policies/        # Authorization rules (Pundit)
└── mailers/         # Email templates

db/
├── migrate/         # Database migrations
└── schema.rb        # Current database schema

config/
├── routes.rb        # URL routing
└── environments/    # Environment-specific settings
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is available for personal and educational use.
