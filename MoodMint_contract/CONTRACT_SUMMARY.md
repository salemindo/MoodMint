# MoodMint Smart Contract

## Overview
MoodMint is an Emotion AI protocol that mints synthetic tokens (MOOD) tied to sentiment analytics, affective computing, and emotional data infrastructure growth.

## Contract Features

### Token Details
- **Token Name**: MoodMint Token
- **Symbol**: MOOD
- **Decimals**: 6
- **Type**: Fungible Token (SIP-010 compatible)

### Core Functionality

#### 1. User Registration
- Users must register before submitting sentiment data
- Tracks registration timestamp and user statistics

#### 2. Sentiment Data Submission
- Users submit emotional/sentiment data with:
  - Sentiment type (e.g., "joy", "anger", "trust")
  - Sentiment score (40-100 range)
  - Data hash for verification
- Automatically mints MOOD tokens based on sentiment score
- Calculates token amount using: (base_rate × score × 100) / max_score

#### 3. Oracle System
- Authorized oracles can batch mint tokens
- Supports up to 100 recipients per batch
- Enables scalable sentiment data processing

#### 4. Sentiment Categories
Predefined sentiment scores:
- Joy: 100
- Trust: 90
- Anticipation: 85
- Fear: 80
- Surprise: 70
- Sadness: 60
- Disgust: 50
- Anger: 40

### Admin Functions
- Add/remove authorized oracles
- Update base mint rate
- Toggle protocol on/off
- Update sentiment score range

### Read-Only Functions
- Get user profile
- Get sentiment data
- Get protocol statistics
- Check oracle authorization
- Calculate mint amounts

## Key Data Structures

### User Profile
```clarity
{
  total-submissions: uint,
  average-sentiment: uint,
  total-minted: uint,
  registered-at: uint
}
```

### Sentiment Data
```clarity
{
  sentiment-type: string-ascii 20,
  sentiment-score: uint,
  token-amount: uint,
  timestamp: uint,
  data-hash: buff 32
}
```

## Security Features
- Owner-only admin functions
- Oracle authorization system
- Input validation for sentiment scores
- User registration requirement
- Protocol enable/disable toggle

## Usage Flow
1. User registers with `register-user()`
2. User submits sentiment data with `submit-sentiment-data()`
3. Contract validates score and mints appropriate MOOD tokens
4. User can transfer tokens using standard SIP-010 `transfer()` function

## Compilation Status
✅ Contract compiles successfully with Clarity v3
⚠️ 5 warnings (expected for user input handling)
