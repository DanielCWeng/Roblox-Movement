# Plan: who builds what

Every lane works in its own clone. **You edit only the files you own.** If you need something from somebody else's file, ARCHITECTURE.md, section 11. Files listed here as "new" don't exist yet; the others are there with typed stubs: keep the signatures, replace the bodies.

## 1. Order and branches

| Wave | Lanes | Branch | Starts from |
|---|---|---|---|
| 1 | CORE_FEEL, CORE_KIT, at the same time | the shared branch | DESIGN |
| 2 | HIKARU, MAGNUS, WITTY, FISCHER, NIEMANN, MAP, INTERFACE, MODES, at the same time | `v3/<lane>` | end of wave 1 |
| 3 | INTEGRATE | the shared branch | all of wave 2 |
| 4 | REVIEW | `v3/review` | INTEGRATE |

**The shared branch** is called `v3` in the briefs. Git can't hold a branch `v3` next to `v3/viewer`; which name is used instead is decided by whoever runs the campaign. It's meant wherever this page says "the shared branch".

Between CORE_FEEL and CORE_KIT: pull before each push, small commits, own files only. Then there is nothing to resolve.

## 2. Files

`*` = everything below. Tests: each lane adds `tests/specs/<lane>_*.spec.luau` and `docs` as listed.

### CORE_FEEL: how it feels
| Files | |
|---|---|
| `shared/Config/Feel` | |
| `shared/Core/` DashCurve, LaunchMath, LagComp, M1Variant, Punches, ComboChain, Guard, ChessClock, HitResolver | pure, exist |
| `server/Body/*` | InputIntake, History, Push, Ragdoll, SlowMotion, MoveBudget exist; new: `Moves/M1`, `Moves/FrontDash`, `MeleeSystem` (registers them), `Dashes`, `DummyFacing` |
| `client/Control/*` | Input, Movement, Motion, Facing, ShiftLock, Predict exist; new: `ControlSystem`, `OthersSystem`, `Vault`, `Vibration` |
| `client/View/*` | Camera exists; new: `CameraSystem`, `Shoulder`, `Shake` |
| `docs/v3/FEEL.md` | keep it true |
| specs feel, core_combo, core_guard | |

**Delivers** FEEL.md in full. **Checked by** FEEL.md, section 12, as automated tests: two clients, 0, 80, 200 ms, lock on, off, and switched in every phase.

### CORE_KIT: what everything is made with, and Gotham
| Files | |
|---|---|
| `shared/` Types, Messages, Net, Check, Boot, Names, Combos, `Characters/init` | shapes: change only with CORE_FEEL's knowledge |
| `shared/Config/` init, Fight, Practice, Art | |
| `shared/Core/` FighterState, EvalBar, Cooldowns, MoveTimeline, KeyframeSampler, SparringBrain, Buttons, ComboMeter, Labels, Frames, TokenBucket | |
| `server/` Main, Events, `Fight/*`, `Sparring/*`, `Characters/init` | Fighters already builds bodies; new: `Behaviours/` Barrage, Grab, Counter, Projectile, Domain; `Clash`; what is behind `Sparring/Sparring` |
| `client/` Main, Events, ClientTypes, Bodies, BodiesSystem, Vitals, `Anim/*`, `Fx/*`, `Sound/*`, `Model/*`, `Moves/*`, `Scenes/*`, `Characters/init` | new: `Anim/SharedPoses`, `Anim/AnimatorSystem`, `Moves/MovesSystem`, `VitalsSystem`, `Scenes/ScenesSystem`, `Scenes/SharedStage`, `Sound/Sequencer`, `Moves/HitboxView` |
| Gotham: `shared/Characters/Gotham`, `server/Characters/Gotham/*`, `client/Characters/Gotham/*`, `docs/v3/characters/gotham.md`, `docs/v3/scenes/{gotham,shared}.md` | |
| `docs/v3/` ARCHITECTURE, ART (sections 4 to 6), CHARACTERS, CUTSCENES, new `HOW_TO_BUILD_A_CHARACTER.md` | |
| `scripts/*`, `tests/` run, T, Roster, Combos, and all specs not named elsewhere | |

**Delivers** everything of ARCHITECTURE.md, sections 3 to 8; Gotham in final quality with domain, awakening, finisher; the clash and the Double King Walk as shared scenes; the partner playing any character.
**Order that lets the others start:** (1) Moves runner, Hits, Strike, messages, so CORE_FEEL can hit something (first hour); (2) Animator, MovePlayer, Fx, Sound; (3) statuses, shots, grabs, minions, awakenings; (4) scenes, domains, clash; (5) Gotham; (6) partner; (7) the how-to page.
**Checked by** a test per behaviour and hook; both players of a scene leaving at every shot; 20 fighters with effects within the limits of ART.md; every Gotham move as four pictures.

Until (1) is there, CORE_FEEL works with bodies from `Fighters.spawn`, which runs today, and tests its moves against `Hitbox` and `Hits` through its own fakes in the test.

### HIKARU, MAGNUS, WITTY, FISCHER, NIEMANN: one character each
| Files | |
|---|---|
| `shared/Characters/<Id>` | the data. `Id`, `Order`, `Name`, slots and labels stay |
| `server/Characters/<Id>/*` | init exists, empty |
| `client/Characters/<Id>/*` | Scenes exists; new: Costume, Poses, Effects, Sounds, Stage, World, Emotes. Fischer has no World; his circle of plain floor is in Effects |
| `docs/v3/characters/<id>.md`, `docs/v3/scenes/<id>.md` | tables by `scripts/kit_tables` |
| `tests/specs/char_<id>.spec.luau` | |

**Delivers** the page of the character, all of it: costume, idle, walk, M1 string, dashes, passive, all moves with air versions, awakened kit, domain with world, shell, break and half for the clash, awakening, finisher, win pose, four emotes, sounds, subtitles, first words, titles reported (`Events.Deed`), Sparring data.
**Their own `Kind`s:**

| Lane | Kinds to write |
|---|---|
| HIKARU | Takes, KingToss, Premove, HikaruKingWalk, ArrowStorm, Hyperbullet, KingLaunch, MouseSlip |
| MAGNUS | Shockwave, KingWalk, Principle, Zugzwang, Simplify; armour stance as passive |
| WITTY | PawnStorm, AlienGambit, TractorBeam, LoyalKnight, RideTheKnight, Bonjour, MartianGambit, BigKingOrder, ThrowMe, Castling |
| FISCHER | SwapPiece, BackRank, Windmill, BackRoom, NoCameras, TheQueen, BestAndBest, EmptyChair; score instead of Eval, walking into domains |
| NIEMANN | SpeaksForItself, FlickedPawn, FoldingBoards, Swagger, GrandEntrance, Rollercoaster, CurtainCall; cards, rounds of the show |

(Gotham, in CORE_KIT: RookSlam, EnPassant, Takeback, DoubleRook, DiscoveredAttack.)

**Checked by** a test for each rule of the page; all verified combos in the running simulation at 0 and 200 ms; every move against all six, with lock on and off; two of the same character in a fight (nothing shared in module variables); every move in four pictures and every scene shot in three; no real name visible.

**Meetings between characters** (who writes what): King Walk against King Walk: both behaviours ask `Fight/KingWalks.meet` (CORE_KIT) while they walk; it plays the shared scene. Fischer in a domain: `Domain:Affects` (CORE_KIT); domain lanes multiply by it. The seam of the clash: every domain lane its own half.

### MAP: the place
| Files | |
|---|---|
| `shared/Config/Place` | |
| `server/World/*`, `client/World/*` | PlaceSystem lays a floor and board today. Files in MAP.md, section 8 |
| the Lighting, Workspace and Terrain part of `default.project.json` | |
| `docs/v3/MAP.md`, ART.md section 8, spec place | |

**Checked by** MAP.md, section 9.

### INTERFACE: what one reads and presses
| Files | |
|---|---|
| `client/Screens/*` | new: `ScreensSystem` (opens and closes, one stack), `Kit/` (Panel, Tile, List, Slider, Icon, Focus, Theme, Scale), one module per screen of GAME.md, section 11, `Words` |
| `docs/v3/ART.md` section 7, GAME.md section 11 | |
| spec `screens_*` | |

**Reads** `Vitals.read()`, `ClientState`, `Settings`, `Input`, `ShiftLock`, `Bodies`, `Events`, `Characters`, `Config`. **Calls** `ClientState.ask`, `Settings.set`, `Input.press/hold`, `MovePlayer.preview`, `Costumes.mannequin`, `Camera.take/give`. **Never** remotes, `UserInputService` for fighting, health attributes for its own HUD.
Until MODES is there: a `Screens/Fake` in the tests that fills `ClientState` with every state (longest names, 20 players, all toasts).
**Checked by** GAME.md, section 16.

### MODES: the game around the fight
| Files | |
|---|---|
| `shared/Config/` Game, Goods, Settings; `shared/Core/KOVerdict` | new pure modules: `Core/Rating`, `Core/Levels`, `Core/Tasks`, `Core/DuelRules`, `Core/Tips` |
| `server/Modes/*`, `server/Vendor/ProfileStore` | Profiles, Duels, JoinSystem exist; new: AskSystem, DuelSystem, Progress, Titles, TaskSystem, Shop, Purchases, EmoteSystem, TutorialSystem, TrainingSystem, BoardsSystem, PrivateSystem, Watch |
| `client/Modes/*` | ClientState, Settings exist; new: ModesSystem (listens to `Mode`, fills ClientState), EmoteSystem, SharedEmotes, Cosmetics, Watch |
| `docs/v3/GAME.md` except section 11; specs goods, `modes_*` | |

**Calls** `Fighters.spawn/remove/place/setArena/setSafe`, `Place.*`, `Sparring/Sparring`; **writes** `Fight/Rules` (private server rates; `MayFight` for lesson and bays) and `fighter.Training`. **Listens to** `Events`. **Checked by** GAME.md, section 16, plus simulated servers with 2 to 20 players and hostile clients.

### INTEGRATE
All files. `README.md`, `ChessShenanigans.rbxl` (only this lane builds it), all `KITREQ_*`, balance after simulated fights, performance, first five minutes. Takes the place of the estimate in `tests/specs/balance.spec.luau`.

### Nobody edits
`shared/Vendor`, `server/Vendor`, `licences/` (new libraries: INTEGRATE, with licence and a line in THIRD_PARTY.md), `docs/guardrails.md`, this page.

## 3. When is something finished?

1. `scripts/check.sh` is green, with new tests for the new rules.
2. It runs in the viewer with two clients at 200 ms without an error in the log.
3. You have looked at the pictures and compared them with ART.md, section 11.
4. Works with keyboard, gamepad and touch, with the lock on and off.
5. Nothing left: no stub, no TODO, no placeholder shape, no unused file, no `print`.
6. Nothing in it breaks [guardrails.md](../guardrails.md).
7. The report says what was measured, what was only seen in the viewer, and what a person must judge in Studio. Never "feels good".

## 4. Known risks, and who watches them

| Risk | Who | What to do |
|---|---|---|
| R15 bodies with `AnimationConstraint` behave differently in Roblox than in the viewer | CORE_KIT, REVIEW | Accept both kinds of joint, write `Transform` only; first item on the Studio checklist |
| Costumes made of parts cost frames with 20 people | CORE_KIT | 25 to 45 parts, 8 beyond 80 studs |
| Domain worlds built in 1.25 s hitch on phones | CORE_KIT | A few parts per frame, ready-made pieces parked and reused |
| Sound ids nobody has heard | all | Names in Library, pick by ear in Studio |
| Too many rules for beginners | INTERFACE, MODES | Rookie Coach first, one line at a time, no wall of text |
| Movement check hits honest players | CORE_FEEL | FEEL.md, section 10; false alarms are worse than cheaters |
| A real person feels hurt or a company objects | all | guardrails.md; when in doubt take it out |
