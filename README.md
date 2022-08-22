Current High Scores
===================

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
