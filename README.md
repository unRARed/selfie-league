Current High Scores
===================

Client-side calls
-----------------

- `bin/client` - takes photos and pushes it via API call below.

### Upload evidence API call

```sh
DATA=$( base64 ~/Desktop/breakers.jpg ) && echo "{\"score\":{\"evidence\":{\"data\":\"data:image/png;base64,$DATA\"}},\"format\":\"json\"}" | \
  curl -k https://localhost:3000/scores \
  -H 'Content-Type: application/json' -d @-
```
