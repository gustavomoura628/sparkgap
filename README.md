# sparkgap

Learn Morse code by ear. sparkgap is an adaptive Koch trainer: it plays one character at full speed,
you type what you heard, and it decides what to play next from your accuracy and reaction time.

No build step, no dependencies. A Python 3.10+ standard-library server and a browser are all it needs.

## Quick start

```sh
./run.sh          # Linux and macOS
run.bat           # Windows (or double-click it)
```

Both start `server.py --open` and pass any extra arguments on to it (for example `--data-dir DIR`).
The app opens at <http://127.0.0.1:8073/>. Press any key to start. Stop the server with `Ctrl+C`.

| Key | Action |
|---|---|
| Letters, digits, `. , ? / =` | Answer |
| `Space` | Play the character again (the reaction time still counts from the end of the first play) |
| `Esc` | Pause and open settings |

## How it works

- **Koch method.** Lessons start with two characters (`K`, `M`) sent at full speed (20 wpm by default).
  A new character unlocks once the last 4 complete lessons played entirely at the current level reach
  90% accuracy together (200 answers, so one lucky lesson is not enough and one off lesson does not reset
  the count). The newest character needs 25 tries of its own with 90% on its last 20, and every character
  needs at least 10 recent tries with 85% over its last 20. The per-character threshold stays below the
  overall one on purpose: every character has to pass at the same moment, so the chances multiply, and a
  90% bar on 20 tries would leave a solid learner blocked most of the time by whichever character just had
  an unlucky miss, more so with every character added. Every character's median reaction time over its last
  20 must also be at or under the unlock ceiling (800 ms by default). Characters follow the LCWO order.
  The ceiling only rules out decoding a character element by element; the faster **target** (500 ms by
  default) is what the lamps, the selection weights and the profile aim for. Reaction time grows with the
  number of characters in play, so a fixed fast target would get harder with every unlock and hold back
  new characters that are already recognised fluently. Both are adjustable in settings, and the ceiling
  never drops below the target.
- **Next character.** The lamp of the next character to unlock turns from grey to blue as the checks get
  closer to passing. Pointing at it (or tapping it) lists every check, where it stands and what it needs.
  Each check scores from 0 to 1: counts against their minimum, accuracy from 50% up to its threshold, and
  reaction time from 1500 ms down to the unlock ceiling. A row scores its weakest check, and the overall figure is
  the mean of the rows. Full blue is kept for the moment every check passes.
- **Sound first.** The app never shows dot-dash patterns. Each new character is introduced by playing it
  a few times, so you learn its sound instead of a chart you decode in your head.
- **Adaptive practice.** Characters you miss or answer slowly (against the target) come up more often.
  The newest character gets extra practice for its first 25 tries. The same character never plays three
  times in a row, and no character is picked more than 2.5 times as often as an even share.
- **Focus and confusions.** The character furthest from passing its unlock check is the focus and comes
  up more often. Each character it is confused with (in either direction, over the last 300 answers) is
  raised towards the focus by twice the pair's mix-up rate, capped at fully matching it. The reasoning:
  an answer is either clear or ambiguous (the pair cannot be told apart, so one is picked). Ambiguous
  answers come out wrong about half the time whatever the picking habit, so the ambiguous share is about
  twice the mix-up rate. Unequal frequencies only reward a picking habit on ambiguous answers, so the gap
  between the two is closed in that proportion: a pair mixed up 10% of the time closes 20% of the gap, and
  only a pair at chance (50%) is fully matched. The focus only moves when another character is clearly
  further behind. The characters panel names the focus, its main confusions and their mix-up rates, and
  rings its lamp; **Hide focus** removes all of it (the selection itself does not change).
- **Reaction time.** Every answer records the time from the end of the first play of the character to the
  key press, so replaying it with `Space` does not restart the clock.
  Accuracy shows whether you know a character; reaction time shows whether you recognise it instantly.
  Lamp brightness combines both.
- **Learning from misses.** After a miss, the app shows the correct character and plays it again.
  The drill continues once you type the correct character. Only your first answer is recorded.

Rules and thresholds live in [`web/js/trainer.js`](web/js/trainer.js) (`RULES`).

## Lessons and statistics

A lesson is 50 answers, about one minute of drilling at full speed. A break of more than 10 minutes
starts a new lesson; otherwise an unfinished lesson continues after a reload. Practice time counts
only active drilling, and pauses do not count.

If no key is pressed for 5 seconds after a character finishes, the drill stops. The unanswered
character is dropped: it is not recorded, and the time since the previous answer counts toward
neither the lesson nor practice time. The next key starts the drill again with a different
character, so the dropped one cannot be remembered and answered late.

Above the prompt, a strip of 50 cells tracks the current lesson. The character being played is a
masked cell, so it cannot be read before it is heard; answered characters are revealed, and misses are
marked in red. Pointing at a cell (or tapping it) shows the reaction time, what was typed on a miss,
and how many times the character was replayed.

While a character is being answered, only the character itself changes on screen: it appears in green
when correct, or in red (the character that was sent) when missed. The line under it gives the reaction
time or, after a miss, what was typed. **Hide text** next to the key hints removes that line and the
hints during the drill, so nothing but the character changes; the choice is remembered. Messages outside
the drill (starting, a new character, an idle stop) always show.

The practice screen also shows, for the last complete lesson:

- **Reaction**: median time from the end of a character to your key press, for correct answers.
- **Accuracy**, **score**, and **copy speed**, each with the change from the lesson before.
- The newest character's progress toward the target, your current run of lessons at 95% or better,
  progress through the current lesson, and today's practice time against the daily goal (15 minutes by default).

The **Profile** page has all-time and today totals, accuracy streaks (longest runs at 100%, 97% and
95%), a lesson-by-lesson heat map per character, reaction time, accuracy and characters unlocked over
time, a per-character reaction chart with its learning rate, per-character averages, hits and misses,
a Morse tree shaded by speed or miss rate, confusion matrices of wrong answers, by direction and folded into pairs (the last 300 answers, the ones used to
pair confused characters, or all time; shaded by the share of the played character's answers), and a practice
calendar.
Every chart can be read with the keyboard (focus it, then use the arrow keys) and has a table view.
Speed and progress colours run from red (slow, 1500 ms) through yellow to green (the target reaction
time); the **Colours** switch at the top of the profile changes them to a dark-to-amber scale instead.

The **Music** switch at the top of the practice page marks answers given while listening to music. It
stays on until switched off, across reloads. The profile compares reaction time and accuracy with and
without music, matching the same character at the same level so a different character mix does not
skew the result.

**Copy speed** is `12000 / (character duration ms + reaction time ms)` in words per minute: the rate at
which characters could be copied if each took its playing time plus your reaction time.
**Score** gives each correct answer `level × 1000 / (reaction ms + 500)` points, then multiplies the
total by the lesson's accuracy, so larger character sets and faster answers score more.

## Data

With the server running, history is appended to `data/attempts.jsonl`, one JSON object per answer:

```json
{"t":"2026-01-01T12:00:00.000Z","mode":"letters","char":"K","answer":"K","correct":true,"rtMs":412,"replays":0,"level":2,"wpm":20,"frequency":600,"lesson":0,"durMs":1180,"charMs":540,"copyWpm":12.9,"music":false,"app":"0.12.1","session":"m3x9k2ab4f","pickProb":0.4821,"focus":"M","focusShown":true,"targetRtMs":500,"unlockRtMs":800,"volume":0.5,"blurred":false,"tzOffsetMin":-180,"latencyMs":21.3}
```

| Field | Meaning |
|---|---|
| `rtMs` | Reaction time from the end of the first play of the character; negative if the answer came before it finished. `null` when it is unknown (see version 4) |
| `rtLastMs`, `replayAtMs` | Only on replayed answers: reaction time from the end of the last play, and when each replay was requested (from the end of the first play) |
| `lesson`, `durMs` | Lesson number and active practice time credited to the answer |
| `charMs`, `copyWpm` | How long the character played, and the resulting copy speed |
| `pickProb` | Probability the trainer had of choosing this character, for correcting the adaptive selection in analysis |
| `focus`, `focusShown` | The focus character when this one was picked (or `null`), and whether the focus was displayed |
| `blurred` | The page lost focus or was hidden while the character was waiting for an answer |
| `latencyMs` | Audio output latency added to the end-of-tone time |
| `app`, `session` | App version and page-load identifier |
| `music`, `targetRtMs`, `unlockRtMs`, `volume`, `tzOffsetMin` | Settings and local time zone offset (minutes east of UTC) at the time |

Older records may lack the newer fields. Reaction times use the key press's own timestamp. Reaction-time
statistics only use correct answers with a known `rtMs`; misses keep their time but never count towards speed.

Events go to `data/events.jsonl` (the browser keeps the most recent 5000): `open` and `close` of the page
(with app version, time zone and browser), `start` of the drill, `pause` and `resume`, `settings` changes,
`intro` of a new character (plays and time spent), `unlock`, `correction` after a miss (time to the correct
key, wrong keys pressed, replays), `idle-stop` (the dropped character), and `hidden`, `visible`, `blur` and
`focus` of the page.
Use `--data-dir` to store data somewhere else. Settings are kept in `settings.json` in the same directory.

Without the server, for example on static hosting, the app keeps history in the browser's `localStorage`.
**Export history** in the settings dialog downloads the history and the event log as JSON, together with
the format and app versions.

### Updating

```sh
git pull
```

Then reload the page. History carries a format version (`data/meta.json`, or `sparkgap.meta` in
`localStorage`). When an update changes the format, the app upgrades existing history on first load,
one version at a time, and keeps a backup of the previous file
(`data/attempts.v<old version>.<timestamp>.jsonl.bak`, or `sparkgap.attempts.backup` in the browser).
History saved by a newer version of the app is never modified by an older one.

| Version | Change |
|---|---|
| 1 | Original format, before versioning |
| 2 | Every answer stores `lesson`, `durMs`, `charMs` and `copyWpm` |
| 3 | Lessons regrouped into 50 answers each (previously one minute of active time) |
| 4 | `rtMs` counts from the end of the first play, not the last replay; the old value moves to `rtLastMs`. Replayed answers recorded before the first-play time was stored get `rtMs: null` |

## Development

```sh
node --test tests/*.test.mjs   # unit tests (Node 18+)
```

To change the history format, append a migration to `MIGRATIONS` in `web/js/migrations.js` with the
next version number, add a row to the version table above, and add a test. A migration must not call
code that may change later; copy any logic it needs into `migrations.js`. Never edit a migration that
has already been released: existing histories have already run it.

| Path | Contents |
|---|---|
| `run.sh`, `run.bat` | Launchers: start the server and open the app |
| `server.py` | Static file server and JSON storage API |
| `web/js/morse.js` | Code table, Koch order, PARIS and Farnsworth timing |
| `web/js/trainer.js` | Unlock rules, character weighting, mastery score |
| `web/js/audio.js` | Web Audio playback with click-free tone shaping |
| `web/js/migrations.js` | History format versions and upgrades |
| `web/js/version.js` | App version recorded with answers and events; bump it with each release that changes behaviour |
| `web/js/stats.js` | Lesson grouping, streaks, practice time, per-character statistics |
| `web/js/charts.js` | SVG line, bar and heat-grid charts with tooltips and table views |
| `web/js/app.js` | Drill UI and keyboard handling |
| `web/js/profile.js` | Profile page |

## License

Code: MIT, see [LICENSE](LICENSE).
The bundled Barlow Semi Condensed font is licensed under the SIL Open Font License 1.1, see [web/fonts/OFL.txt](web/fonts/OFL.txt).
