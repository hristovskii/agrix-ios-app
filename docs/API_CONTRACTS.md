# Agrix iOS — API contracts

Sources:

- Pl@ntNet docs (my.plantnet.org/doc/api/identify and /diseases, read 2026-12-21). No public OpenAPI spec exists.
- The backend models in `agrix-backend/Domain/Models` and `Web/Response`.
- Open-Meteo docs (open-meteo.com/en/docs).

The JSON samples below are the exact content of `Agrix/Resources/MockData/*.json` (extracted from this file in Phase 2). Mock services and decoding tests both read those files, so **change a sample here and in the file together**.

Reference image URLs in the mocks point at Wikimedia Commons, because the real `bs.plantnet.org` URLs need a live request. Unknown JSON fields are ignored: the DTOs decode only what the app uses.

---

## 1. Pl@ntNet — plant identification

`POST https://my-api.plantnet.org/v2/identify/all`

| Query param | Value used | Notes |
|---|---|---|
| `api-key` | from `AppSecrets` | required |
| `lang` | `en` | |
| `nb-results` | `3` | |
| `include-related-images` | `true` | adds `results[].images[]` |
| `no-reject` | `false` | non-plant photos give 404 |

Multipart body (`multipart/form-data`): `images` (JPEG, ≤ 5 files, ≤ 50 MB total), `organs` (one per image, in order: `auto`, `leaf`, `flower`, `fruit`, `bark`). The app sends one image.

Response (`plantnet_identify.json`):

```json
{
  "query": {
    "project": "all",
    "images": ["a1f3c0d2e4b5968778695a4b3c2d1e0f"],
    "organs": ["leaf"],
    "includeRelatedImages": true,
    "noReject": false,
    "type": null
  },
  "predictedOrgans": [
    { "image": "a1f3c0d2e4b5968778695a4b3c2d1e0f", "filename": "scan.jpg", "organ": "leaf", "score": 0.91204 }
  ],
  "language": "en",
  "preferedReferential": "k-world-flora",
  "bestMatch": "Solanum lycopersicum L.",
  "results": [
    {
      "score": 0.87412,
      "species": {
        "scientificNameWithoutAuthor": "Solanum lycopersicum",
        "scientificNameAuthorship": "L.",
        "genus": { "scientificNameWithoutAuthor": "Solanum", "scientificNameAuthorship": "", "scientificName": "Solanum" },
        "family": { "scientificNameWithoutAuthor": "Solanaceae", "scientificNameAuthorship": "", "scientificName": "Solanaceae" },
        "commonNames": ["Tomato", "Garden tomato"],
        "scientificName": "Solanum lycopersicum L."
      },
      "images": [
        {
          "organ": "leaf",
          "author": "Wikimedia Commons",
          "license": "cc-by-sa",
          "date": { "timestamp": 1690000000000, "string": "July 22, 2023" },
          "url": {
            "o": "https://upload.wikimedia.org/wikipedia/commons/7/72/Tomato_plant.jpg",
            "m": "https://upload.wikimedia.org/wikipedia/commons/7/72/Tomato_plant.jpg",
            "s": "https://upload.wikimedia.org/wikipedia/commons/7/72/Tomato_plant.jpg"
          },
          "citation": "Wikimedia Commons / Pl@ntNet, cc-by-sa"
        },
        {
          "organ": "fruit",
          "author": "Wikimedia Commons",
          "license": "cc-by-sa",
          "date": { "timestamp": 1690000000000, "string": "July 22, 2023" },
          "url": {
            "o": "https://upload.wikimedia.org/wikipedia/commons/8/89/Tomato_je.jpg",
            "m": "https://upload.wikimedia.org/wikipedia/commons/8/89/Tomato_je.jpg",
            "s": "https://upload.wikimedia.org/wikipedia/commons/8/89/Tomato_je.jpg"
          },
          "citation": "Wikimedia Commons / Pl@ntNet, cc-by-sa"
        }
      ],
      "gbif": { "id": "2930137" }
    },
    {
      "score": 0.06108,
      "species": {
        "scientificNameWithoutAuthor": "Solanum pimpinellifolium",
        "scientificNameAuthorship": "L.",
        "genus": { "scientificNameWithoutAuthor": "Solanum", "scientificNameAuthorship": "", "scientificName": "Solanum" },
        "family": { "scientificNameWithoutAuthor": "Solanaceae", "scientificNameAuthorship": "", "scientificName": "Solanaceae" },
        "commonNames": ["Currant tomato"],
        "scientificName": "Solanum pimpinellifolium L."
      },
      "images": []
    },
    {
      "score": 0.01237,
      "species": {
        "scientificNameWithoutAuthor": "Physalis philadelphica",
        "scientificNameAuthorship": "Lam.",
        "genus": { "scientificNameWithoutAuthor": "Physalis", "scientificNameAuthorship": "", "scientificName": "Physalis" },
        "family": { "scientificNameWithoutAuthor": "Solanaceae", "scientificNameAuthorship": "", "scientificName": "Solanaceae" },
        "commonNames": ["Tomatillo"],
        "scientificName": "Physalis philadelphica Lam."
      },
      "images": []
    }
  ],
  "version": "2025-01-17 (7.3)",
  "remainingIdentificationRequests": 497
}
```

Mapping to `IdentificationMatch`:

- `title` = `commonNames.first ?? scientificNameWithoutAuthor`
- `subtitle` = `scientificName`
- `family` = `family.scientificName`
- `score` = `score`
- `referenceImageURLs` = `images[].url.m`

`images` is optional, so the DTO decodes it as `[PlantNetImage]?`. The `gbif` id here is illustrative; the DTO doesn't decode it.

## 2. Pl@ntNet — disease identification

`POST https://my-api.plantnet.org/v2/diseases/identify`

Same query params, minus the project path segment; there is also no `type` or `detailed`. Same multipart fields: `images`, `organs`. It costs 1 request from the same daily quota.

`results[].name` is an **EPPO code** and `description` is the human-readable label (it can be in Latin, or in the requested language).

Response (`plantnet_diseases.json`):

```json
{
  "query": {
    "images": ["b7e2d4f6a8c0e1f3a5b7c9d1e3f5a7b9"],
    "organs": ["leaf"],
    "includeRelatedImages": true,
    "noReject": false
  },
  "language": "en",
  "results": [
    {
      "name": "PHYTIN",
      "score": 0.78113,
      "description": "Phytophthora infestans (late blight)",
      "images": [
        {
          "organ": "leaf",
          "author": "Wikimedia Commons",
          "license": "cc-by-sa",
          "date": { "timestamp": 1702309142589, "string": "December 11, 2023" },
          "url": {
            "o": "https://upload.wikimedia.org/wikipedia/commons/a/aa/Late_blight_on_potato_leaf_2.jpg",
            "m": "https://upload.wikimedia.org/wikipedia/commons/a/aa/Late_blight_on_potato_leaf_2.jpg",
            "s": "https://upload.wikimedia.org/wikipedia/commons/a/aa/Late_blight_on_potato_leaf_2.jpg"
          },
          "citation": "Wikimedia Commons / Pl@ntNet, cc-by-sa"
        }
      ]
    },
    {
      "name": "ALTESO",
      "score": 0.11824,
      "description": "Alternaria solani (early blight)",
      "images": [
        {
          "organ": "leaf",
          "author": "Wikimedia Commons",
          "license": "cc-by-sa",
          "date": { "timestamp": 1702309142589, "string": "December 11, 2023" },
          "url": {
            "o": "https://upload.wikimedia.org/wikipedia/commons/0/04/Alternaria_solani_-_leaf_lesions.jpg",
            "m": "https://upload.wikimedia.org/wikipedia/commons/0/04/Alternaria_solani_-_leaf_lesions.jpg",
            "s": "https://upload.wikimedia.org/wikipedia/commons/0/04/Alternaria_solani_-_leaf_lesions.jpg"
          },
          "citation": "Wikimedia Commons / Pl@ntNet, cc-by-sa"
        }
      ]
    },
    {
      "name": "SEPTLY",
      "score": 0.04317,
      "description": "Septoria lycopersici (Septoria leaf spot)",
      "images": []
    }
  ],
  "version": "2025-08-08 (7.4)",
  "remainingIdentificationRequests": 496
}
```

Mapping to `IdentificationMatch`:

- `title` = `description ?? name`
- `subtitle` = `name` (EPPO code)
- `family` = nil
- `score` = `score`
- `referenceImageURLs` = `images[].url.m`

Treatment and prevention text comes from `disease_care.json`, keyed by `name` (the EPPO code). The `default` entry covers codes not in the file. Shape:

```json
{
  "PHYTIN": { "treatment": "…", "prevention": "…" },
  "default": { "treatment": "…", "prevention": "…" }
}
```

## 3. Pl@ntNet — errors

The docs give no error body shape, so the app maps on the status code alone:

| Status | Meaning (docs) | `APIError` | Message shown |
|---|---|---|---|
| 400 | bad request | `.badRequest` | "The photo could not be processed. Try another one." |
| 401 / 403 | missing or invalid key | `.unauthorized` | "The Pl@ntNet API key is missing or invalid." |
| 404 | "Species not found", or a non-plant photo was rejected | `.notFound` | "No plant recognised. Try a closer, well-lit photo of one organ." |
| 413 | upload too large (inferred from the 50 MB limit) | `.payloadTooLarge` | "The photo is too large." |
| 429 | daily quota exceeded (`Retry-After` header) | `.rateLimited` | "Daily identification quota reached. Try again tomorrow or use demo mode." |
| other / no network | | `.server(code)` / `.network` | "Something went wrong. Check your connection and retry." |

## 4. Open-Meteo — current weather

`GET https://api.open-meteo.com/v1/forecast?latitude=41.9981&longitude=21.4254&current=temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m&timezone=auto`

No API key is needed. Response (`openmeteo_current.json`):

```json
{
  "latitude": 42.0,
  "longitude": 21.42,
  "generationtime_ms": 0.0431,
  "utc_offset_seconds": 3600,
  "timezone": "Europe/Skopje",
  "timezone_abbreviation": "CET",
  "elevation": 245.0,
  "current_units": {
    "time": "iso8601",
    "interval": "seconds",
    "temperature_2m": "°C",
    "relative_humidity_2m": "%",
    "precipitation": "mm",
    "weather_code": "wmo code",
    "wind_speed_10m": "km/h"
  },
  "current": {
    "time": "2026-12-21T12:15",
    "interval": 900,
    "temperature_2m": 18.4,
    "relative_humidity_2m": 88,
    "precipitation": 0.2,
    "weather_code": 61,
    "wind_speed_10m": 9.7
  }
}
```

The DTO decodes `current.{time, temperature_2m, relative_humidity_2m, precipitation, weather_code, wind_speed_10m}` and `timezone`.

`time` is local time without an offset, so it is kept as a String and shown as-is.

On error, the response is HTTP 400 with `{"error": true, "reason": "<text>"}`; the app shows `reason`.

WMO `weather_code` → label and SF Symbol:

| Codes | Label | Symbol |
|---|---|---|
| 0 | Clear sky | `sun.max` |
| 1, 2 | Mainly clear / partly cloudy | `cloud.sun` |
| 3 | Overcast | `cloud` |
| 45, 48 | Fog | `cloud.fog` |
| 51–57 | Drizzle | `cloud.drizzle` |
| 61–67, 80–82 | Rain | `cloud.rain` |
| 71–77, 85, 86 | Snow | `cloud.snow` |
| 95–99 | Thunderstorm | `cloud.bolt.rain` |

## 5. Fungal disease risk (local rule, not an API)

`FungalRisk.assess(temperatureC:humidity:)`:

- **High**: RH ≥ 85 % and 15 °C ≤ T ≤ 25 °C
- **Medium**: RH ≥ 70 % (or RH ≥ 85 % outside that temperature band)
- **Low**: otherwise

It is a simplified rule of thumb, based on the fact that leaf wetness and mild temperatures favour blights and mildews. The UI says so: "Simple estimate from humidity and temperature — not agronomic advice". With the mock sample (18.4 °C, 88 %), the result is **High**.

## 6. Google Gemini — explanation of a result

`POST https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent`, key in the `x-goog-api-key` header.

- **Models:** `gemini-3.5-flash-lite`, once more if that fails, then `gemini-3.8-flash` (25 s timeout each, `thinkingLevel: medium`).
- **Sent:** a prompt with the names, codes and scores of up to three matches. Not the photo, the location or the notes.
- **Requested:** `generationConfig.responseFormat.text` with a JSON schema that has one string per topic. Diseases: `overview`, `cause`, `symptoms`, `treatment`, `prevention`. Plants: `overview`, `growing`, `water`, `sunlight`, `harvest`, `kitchen`.
- **Received:** the JSON is text inside `candidates[0].content.parts[].text`. Blocked, cut-off or empty answers count as errors, and so do Macedonian answers with letters Macedonian does not have.
- **Errors:** an invalid key gives 400 (`API_KEY_INVALID`), a used-up quota 429, an overloaded model 503. The scan and the stored advice stay on screen either way.

Sample texts for demo mode: `ai_analysis.json` and `ai_analysis_mk.json`.
