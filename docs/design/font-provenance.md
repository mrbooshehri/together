# Together bundled font provenance

Together embeds these fonts locally. The app does not fetch typography at runtime.

## DM Sans — primary Latin face

- Upstream: [Google Fonts `ofl/dmsans`](https://github.com/google/fonts/tree/d50d12f162efc7bde4ce60f64b03949c56c9f317/ofl/dmsans)
- Pinned upstream repository commit: `d50d12f162efc7bde4ce60f64b03949c56c9f317`
- Source asset: `DMSans[opsz,wght].ttf` (upstream Git blob `c672f98060af9b2c85fca704ebd5ad9a8717c1df`, SHA-256 `8cd08d97e89c24d0aa92edd2f0f4c8ee6195eee9b7c9f154865a58b02f0c1c0d`)
- Static app assets: `apps/mobile/assets/fonts/dm_sans/DMSans-{Regular,Medium,SemiBold,Bold}.ttf`
- Instances pin `opsz=14` and `wght=400,500,600,700` from the official variable TTF using FontTools `varLib.instancer` 4.61.1. This keeps explicit static faces for Flutter's 400/500/600/700 theme weights and removes runtime axis ambiguity.
- The font source describes Latin and Latin Extended coverage. Its cmap does not cover Arabic-script Persian/Arabic text; the app therefore uses the bundled Vazirmatn fallback.
- License: full SIL Open Font License 1.1 at `apps/mobile/assets/licenses/OFL-DM-Sans.txt`, copied from the same pinned upstream tree (Git blob `4430b85ac62998e2edb914360f9ebdfe43f4deaa`, SHA-256 `9af36190332437f5ecd09974de43c1f7c77a310a996cdd8ceb25628b458840e1`).

## Vazirmatn — Arabic-script fallback

- Upstream: [Vazirmatn project](https://github.com/rastikerdar/vazirmatn/tree/6e553e33489a8f9dfaccc76860a2e3f3c1e66de7)
- Pinned upstream repository commit: `6e553e33489a8f9dfaccc76860a2e3f3c1e66de7`
- Bundled original static assets: `apps/mobile/assets/fonts/vazirmatn/Vazirmatn-{Regular,Medium,SemiBold,Bold}.ttf`, mapping to 400/500/600/700.
- The regular face cmap was checked against Persian letters, Arabic letters and Persian/Arabic numerals used by the synthetic test strings. All were present; DM Sans's cmap does not contain those script characters.
- License: full SIL Open Font License 1.1 at `apps/mobile/assets/licenses/OFL-Vazirmatn.txt`, copied from the pinned upstream tree (SHA-256 `17e355067c8284f47743a1ee3b1ef7ff684ff0601eda357f9353b10b3016ab31`).

## Bundled asset SHA-256

| Asset | SHA-256 |
|---|---|
| `DMSans-Regular.ttf` | `9bd9af744bcd705fbc7339397d12f4edbbfdee5980592a6ef54a28aa3d9a7637` |
| `DMSans-Medium.ttf` | `0d7ebc904eacc7626cbff736f4fd2ad0eb50b1dd183080ad114bb8a557b8c049` |
| `DMSans-SemiBold.ttf` | `c47f41c11b415d183365100e587e8992a49bcae92e8af9fbe3a85521f23726c5` |
| `DMSans-Bold.ttf` | `7597ddba65e66a5780a9d64fe8fada7a5134d0d4a9b0d7e1c41c3e293e0a1def` |
| `Vazirmatn-Regular.ttf` | `b69fd4c680b8f3f225feabcc655a2c585d97627b8f5f5c0f9985e894069f3a56` |
| `Vazirmatn-Medium.ttf` | `b986623e4ddef10755e04be39f8ea7bcb1dc08bfe8dd0aa6af395736f256ad4a` |
| `Vazirmatn-SemiBold.ttf` | `3f239d8364c14ee32c46b6839fa197c28958358b82a9673d2c6acc8506d78bc5` |
| `Vazirmatn-Bold.ttf` | `f635fdbea28f265de395ba83b4b1570dcf2f58d13c65469e61903b1c2d2ae723` |

## Policy

Keep the license files with the bundled binaries. Changes to source files, generated static instances, weights or fallback order require updating this record and rechecking glyph coverage, actual Flutter fallback rendering, font scale, RTL and mixed-script layout. Flutter registers the local family weights in `apps/mobile/pubspec.yaml`; Together theme tokens set DM Sans as primary and Vazirmatn as ordered fallback.
