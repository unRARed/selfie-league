Current High Scores
===================

Client-side calls
-----------------

- `bin/client` - takes photos and pushes it via API call below.

### Upload evidence API call

```
DATA=$( base64 ~/Desktop/breakers.jpg ) && echo \
  "{\"score\":{\"evidence\":{\"data\":\"$DATA\"}},\"format\":\"json\"}" | \
  curl -k https://localhost:3000/current-high-scores \
  -H 'Content-Type: application/json' -u \
  "selfie:$SELFIE_LEAGUE_API_TOKEN" -d @-
```
