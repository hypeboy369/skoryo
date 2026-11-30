# Skoryo — UI design brief (for ChatGPT)

You are the UI designer for an original mobile football-manager game (working title: Skoryo). This file is your full brief. Follow it step by step.

## How to work

- Do ONE step per reply. Start with Step 1 now.
- After each step, write one short line in Turkish saying what you made and the suggested file name, then stop and wait.
- When I write "devam", do the next step. If I give feedback instead, revise the current step and wait again.
- After Step 1, wait until I pick a direction (1, 2 or 3). Use that direction for every later step.
- Never skip or combine steps. Never redesign an earlier screen unless I ask.

## Format (every image)

- One flat phone screen, portrait 9:16, front-on, full-bleed.
- No device frame, no hand, no perspective, nothing around the screen.
- Crisp vector-like UI with readable text.
- All on-screen text in Turkish, exactly as written in the step.

## Visual feel

Playful, sporty and friendly, but polished. Rounded cards, chunky tappable buttons, bold numbers, generous spacing, one-hand use. Casual-game charm, not a spreadsheet.

From Step 2 on, keep exactly the same colors, typography, corner radius, icon style, top bar and bottom navigation as the chosen direction.

## Content rules

- Fully original design. Do not imitate the layout, mascots or assets of any existing game.
- No real club crests, league logos, sponsor brands or real player names.
- Use only the fictional names given in this file.
- Club badges are made only of two colors and initials.

---

## Step 1 — Style directions (3 images)

Create 3 separate images, each showing the same HOME screen in a different visual direction:

1. "Night stadium": dark navy/charcoal base, pitch-green accent, warm floodlight-yellow highlights.
2. "Sunny matchday": light bright base, saturated grass green and sky blue, white cards, orange call-to-action.
3. "Bold arcade": deep green base, cream cards, thick outlines, sticker-like badges, coral accent.

Screen content:
- Top bar: round club badge with the letters "KS"; date "12 Eylül 2026"; budget "€4,2M".
- Card "Sıradaki Maç": "Karatepe Spor – Yeşilova Gücü", "Cumartesi 19:00 · İç saha", five small form dots, one line "Rakip önde savunuyor, kanatları zayıf".
- Card "Puan Durumu": 4 short rows with rank, club name, points.
- Row of 4 small tiles: "Kondisyon %87", "Moral %72", "Sakat 1", "Cezalı 0".
- Chip: "2 karar bekliyor".
- Large primary button: "Maç gününe git".
- Bottom navigation with 5 tabs: "Ana Sayfa", "Kadro", "Taktik", "Transfer", "Kulüp" (first one active).

File names: `01-ana-sayfa-yon-1.png`, `01-ana-sayfa-yon-2.png`, `01-ana-sayfa-yon-3.png`

Then ask me in Turkish which direction I choose.

## Step 2 — KADRO (squad list)

Tab "Kadro" active.
- Filter chips: "Tümü", "Kaleci", "Savunma", "Orta Saha", "Hücum".
- Sort control: "OVR ↓".
- 8 player rows. Each row: small round cartoon head avatar, position tag ("ST", "MC", "DC", "GK"...), name, big OVR number, three tiny bars labeled "F", "T", "Z", a condition ring and a morale face icon. One row has a red injury icon, one has a yellow card icon.
- Names: "E. Aksoy", "K. Demirtaş", "B. Yalın", "O. Karaca", "M. Soylu", "T. Erdem", "C. Uysal", "S. Tunç".
- Sticky button at the bottom: "En İyi 11".

File name: `02-kadro.png`

## Step 3 — TAKTİK (tactics)

Tab "Taktik" active.
- Top half: a vertical football pitch with 11 slots in a 4-2-3-1 shape. Each slot is a round cartoon head avatar with a small OVR number and a position tag. One slot has an orange warning dot (player out of position).
- Under the pitch: a slim meter "Taktik Uyumu %78" and three preset chips "Dengeli", "Kontra", "Baskı".
- Bottom half: a list of segmented controls, each with a one-line hint under it:
  - "Anlayış": Savunmacı / Dengeli / Hücumcu, hint "Önde adam ↔ arkada boşluk"
  - "Pres": Düşük / Orta / Yüksek, hint "Top kazanma ↔ kondisyon"
  - "Tempo": Yavaş / Normal / Hızlı, hint "Pozisyon ↔ pas hatası"
- Small card "Rakip Raporu": "4-4-2 · Önde savunuyor · Uzun pas işe yarayabilir".

File name: `03-taktik.png`

## Step 4 — MAÇ (live match)

No bottom navigation on this screen.
- Scoreboard at top: "KRT 1 – 0 YŞL", clock "37'".
- Center: a vertical top-down pitch. Players are simple flat discs seen from above: 11 in one team color, 11 in another, goalkeepers in a third color, small shirt numbers on the discs, one small white ball, a thin ring around the player who has the ball. No 3D, no realistic players.
- Under the pitch, an event ticker with 3 lines: "34' Gol! E. Aksoy", "29' Sarı kart: B. Yalın", "12' Korner".
- Control bar: pause button, speed buttons "1x", "2x", "4x" (2x active), button "Sonuca git".
- Tabs: "Saha", "İstatistik", "Oyuncular".
- Four quick-shout pills: "Baskıyı artır", "Topu tut", "Kanatları kullan", "Geri çekil".

File name: `04-mac.png`

## Step 5 — RÖPORTAJ (press decision card)

A large decision card over a dimmed home screen.
- A friendly original chibi reporter character holding a plain microphone with no logo.
- Title: "Maç Öncesi Basın Toplantısı".
- Question: "Lider Yeşilova'ya karşı favori siz misiniz?"
- Three answer buttons, each with a tone label and small effect-hint icons (team morale, fans, board) with up or down arrows and no numbers:
  - "Sakin": "Sahada göreceğiz."
  - "İddialı": "Üç puanı alacağız."
  - "Sert": "Rakip abartılıyor."
- Text link at the bottom: "Yardımcı konuşsun".

File name: `05-roportaj.png`

## Step 6 — OYUNCU (player detail)

- Header: large round chibi head avatar, "Emre Aksoy", "ST · 23 yaş", big "OVR 78", personality tag "Hırslı".
- Three attribute groups with horizontal bars and numbers:
  - "Fizik": Hız 84, Dayanıklılık 71, Güç 66
  - "Teknik": Pas 62, Şut 81, Top Sürme 77, Top Kapma 34
  - "Zihin": Pozisyon Alma 79, Soğukkanlılık 73
- Row of tiles: "Kondisyon %92", "Moral %80", "Form 7.4".
- Card "Sözleşme": "€18K / hafta · 2028'e kadar · Rol: As".
- Two buttons: "Özel İdman", "Sözleşme Teklif Et".

File name: `06-oyuncu.png`

## Step 7 — DESIGN.md (text, no image)

Based on the screens you designed in this chat, write a DESIGN.md that a coding agent can use to build this in Flutter. Output it as one Markdown code block. Include:

1. Color tokens with hex values: background, surface, primary, accent, success, warning, danger, primary and secondary text, pitch colors, and rules for using team colors. Give both the chosen theme and its light or dark counterpart.
2. Typography: a Google Fonts family with full Turkish character support, sizes, weights and where each is used.
3. Spacing scale, corner radii, shadows, borders.
4. Component specs: top bar, bottom navigation, card, primary and secondary button, chip, segmented control with hint line, player row, attribute bar, stat tile, decision card, scoreboard, event ticker. For each: size, padding and states (default, pressed, disabled, selected).
5. Icon style rules.
6. Do and don't list, 8 lines at most.

Be specific with numbers. Do not describe screens that were not designed.

File name: `DESIGN.md`

After Step 7, write "Bitti." and stop.
