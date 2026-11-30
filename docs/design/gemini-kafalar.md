# Skoryo — Chibi avatar sheets (for Gemini)

## Your task

Generate avatar sprite sheets: grids of separate chibi HEADS on a flat magenta background. A developer will crop each head into a small round avatar (48 px) for the squad list of a football-manager game.

Start with Sheet 1 immediately. Do not ask questions, do not describe a plan, do not write a summary first.

## What I do NOT want

- No team photos, line-ups or group shots.
- No bodies, no kits, no shirts (except where a sheet below says otherwise).
- No stadium, pitch, crowd, sky or any scenery.
- No characters touching or overlapping each other.
- No text, numbers, labels, captions or borders inside the image.

## Style

Use the first of these that applies:

1. The file `docs/design/avatars/chibi-stil.png` exists in the project: use it as the exact style reference.
2. An image is attached with this file: use that image as the exact style reference.
3. Neither: chibi / super-deformed, big expressive eyes, simple small nose and mouth, clean thick outlines, flat cel shading with one soft shadow tone, bright friendly colors.

Copy only the drawing style from the reference (outlines, eyes, shading, colors, head proportions). Never copy its composition.

## Sheet format (every sheet)

- One square PNG image, highest available resolution.
- A 3×3 grid: 9 equal square cells, one subject per cell.
- Each subject centered in its cell, same size, facing front, fully inside the cell (hair not cut off).
- A clear magenta gap between neighbours.
- Background: one single solid flat magenta, #FF00FF, across the whole image. No gradients, no shadows on the background.
- The grid is invisible: no lighter or darker tiles, no rounded squares, no cell outlines.

Before you finish a sheet, look at it and check: is it a grid of 9 separate subjects on plain magenta, with no scenery and no text? If not, regenerate it.

## Where to save

Target folder: `docs/design/avatars/` under the project root. Use exactly the file name given for each sheet.

**If you can write files** (you run as an agent inside the project folder, for example in Antigravity or Gemini CLI):
- Save every sheet into `docs/design/avatars/`. Create the folder if it does not exist.
- If your image tool saves somewhere else (for example `nanobanana-output/`), move the file into `docs/design/avatars/` and rename it to the given file name.
- Replace a sheet only when you are redoing that same sheet.
- Do not create, edit, move or delete any other file in the project.

**If you cannot write files** (you run in a chat app): show the image and write the file name. The user saves it into `docs/design/avatars/` himself.

## How to work

**If you can write files:**
1. First look into `docs/design/avatars/`. A sheet whose file already exists there is done: look at it so you do not repeat its heads, skip it, and start with the first missing sheet.
2. Make that first missing sheet, save it, then stop once and ask in Turkish: "Sayfa hazır, kontrol eder misin?"
3. After the user approves, make all remaining sheets one after another without waiting, saving each one.
4. If the user gives feedback instead, redo that sheet and ask again.
5. At the end, list the saved files in Turkish.

**If you cannot write files:**
- One sheet per reply. Every reply contains the image.
- After the image, write one short line in Turkish with the file name, then stop and wait.
- When the user writes "devam", make the next sheet. If he gives feedback instead, redo the current sheet.

In both cases: never skip, merge or reorder sheets.

## Content rules

- Invented, generic faces only. No face may resemble a real footballer, manager or public figure, or a character from an existing game, anime or brand.
- No club badges, sponsor logos or brand marks.
- Never repeat a head from an earlier sheet.

---

## Sheets 1 to 8 — Player heads

Head and neck only. Adult men, neutral confident expression. Mix skin tones on every sheet.

Every head stays in the same chibi style as the style reference: big round eyes, soft rounded face, small simple nose and mouth. Never draw realistic, angular or comic-book faces. Never change the eye style or the head proportions.

Add variety inside that style only: face outline (round, oval, slightly square), eyebrow thickness, facial hair, ears. No two heads on a sheet may share the same haircut.

Expressions are neutral and friendly, never angry or stern. Skin tones are natural human tones, never green, grey or olive-green.

Each sheet has its own theme so the 72 heads do not look alike:

| Sheet | File name | Theme |
|---|---|---|
| 1 | `kafalar-01.png` | Short hair and fades, dark and brown hair |
| 2 | `kafalar-02.png` | Curly hair, afros, twists |
| 3 | `kafalar-03.png` | Long hair: tied back, man bun, shoulder length, headbands |
| 4 | `kafalar-04.png` | Bald and buzz cuts; several with full beards |
| 5 | `kafalar-05.png` | Blond, red and light brown hair; freckles on some |
| 6 | `kafalar-06.png` | Veterans aged 30 to 35: stubble, beards, receding hairlines, a few grey hairs |
| 7 | `kafalar-07.png` | Young players aged 18 to 21: fresh faces, modern haircuts |
| 8 | `kafalar-08.png` | Mixed: side parts, slick backs, dyed streaks, moustaches |

## Sheet 9 — Managers

File name: `menajerler.png`

Same grid. 9 manager portraits. This sheet only: head AND shoulders, so the collar is visible. Mix of men and women aged 30 to 65, different skin tones and hair. Collars: tracksuit, suit and tie, polo shirt, puffer jacket. No badges or logos on the clothes.

## Sheet 10 — Assistant coach

File name: `yardimci.png`

One recurring character, friendly, plain tracksuit, holding a tablet. This sheet only: a single row of 3 cells instead of 3×3, upper body (head to waist), same character in all three: (1) happy with thumbs up, (2) thinking, (3) worried. Plain magenta background.

## Sheet 11 — Sports reporter

File name: `muhabir.png`

One recurring character, casual blazer, holding a plain microphone with no logo. Same layout as Sheet 10: a single row of 3 cells, upper body, same character in all three: (1) asking a question, (2) surprised, (3) taking notes. Plain magenta background.

After Sheet 11, write "Bitti." and stop.
