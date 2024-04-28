Selfie League
=============

The original Selfie League: a high-score tracker for pinball leagues built
around **Velma**, a simple ESP32-CAM IoT device (firmware in the companion
[`velma`](https://github.com/unRARed/velma) repo). Each Velma taps into
whatever 5v (or 12v, stepped down to 5v) power it can find inside the
machine and mounts on the playfield with a view of the backglass/DMD. It
snaps a photo roughly once a minute and submits it to this Rails app as
"evidence" of the current high score, identified by the device's MAC
address.

Scores are curated from that photo evidence, credited to a player, and
published to a leaderboard per machine/venue — no manual score entry, no
trusting people to self-report their own high scores.

There's a separate, later project — [`selfie_league_react`](https://github.com/unRARed/selfie_league_react) —
that explored a simpler idea for the same "Selfie League" concept: instead of
a dedicated camera device on the machine, a player takes a selfie with their
own score. That's a distinct app from this one.

Client-side calls
-----------------

- `bin/client` - takes photos and pushes it via API call below.

### Upload evidence API call

```
DATA=$( base64 ./app/assets/images/evidence-example.jpg ) && echo \
  "{\"score\":{\"evidence\":{\"data\":\"$DATA\"}, \
  \"velma_attributes\": {\"mac\":\"93:47:09:27:ce:37\"}},\
  \"format\":\"json\"}" | \
  curl -k https://localhost:3000/current-high-scores \
  -H 'Content-Type: application/json' -u \
  "selfie:$SELFIE_LEAGUE_API_TOKEN" -d @-
```
Development
-----------

### Tunnel to get around iOS self-signed Bullshit

Run: `bin/native_dev`

### User accounts

    Email: user1@example.com # user2@, user3@, etc. (up to 12)
    Password: password
