# Tiers: Floor, Reflex, Finish

Every rule sits in one tier.

- **Floor**: never ships. One failure blocks the release.
- **Reflex**: a default that makes screens look generated. Allowed only with a written reason in
  the plan or in the `DESIGN.md` "Reflex exceptions" table that names a user need (for example:
  "the table is the content"), not a preference. Without a reason, remove it.
- **Finish**: polish. Fix it when it is cheap. It never blocks.

A screen with zero Reflex hits can still be dull. The idea sentence and the visual language give
character. These lists only remove the defaults.

**House style first.** When the product has a house style, its own choices are not Reflex hits.
A product that already uses pill buttons keeps them. Check only new work against the Reflex
list.

A house-style value that fails a Floor item in new code (an accent with too little contrast) is
still a Floor failure. The fix is a new or changed token that the user decides, never a silent
restyle of existing screens.

A "Proof we have" line or a Reflex exception added in the same change counts only after the user
confirms it.

Column "Script": **yes** means a script or a lint rule can find it (on the code or on the
rendered page). **eye** means a person or a vision review must judge it.

## Floor

| # | Rule | Test | Script |
|---|---|---|---|
| F1 | Text contrast | Body text 4.5:1 or more against its real background. Large text and UI parts 3:1. | yes |
| F2 | Focus visible | Tab through the screen. Every control shows a clear focus ring. | yes (style present), eye (visible) |
| F3 | Keyboard use | Every action works with the keyboard alone. No click handler on a plain block element. | yes |
| F4 | Reduced motion | With reduced motion on, no element moves more than a fade. | yes |
| F5 | No invented proof | Every review, logo, number, prize and quote is on the "Proof we have" list in `DESIGN.md` or in the brief, with a source the user confirmed. | yes (against the list) |
| F6 | Phone width works | At 320 and 375: no horizontal scroll, no cut text, navigation works. | yes |
| F7 | Tap targets | Per the platform guide: the main action of a view and the navigation 44 px on the web, 44 pt on iOS, 48 dp on Android. Other controls, also in a compact tool: 24 px or more (the WCAG 2.2 minimum), with 8 px between targets. | yes |
| F8 | Content visible | Content is visible without script and with the tab in the background. Nothing stuck at opacity 0. | yes |
| F9 | Labels and names | Every input has a label. Every image has alt text (empty for decoration). The page has a language set. | yes |
| F10 | Errors in place | Each error sits next to its field, names the field and keeps the input. | yes |
| F11 | Working links | Every link and asset loads. No console errors. No link without a target. | yes |

## Reflex

Each item is allowed only with a written reason in the plan or in the `DESIGN.md` "Reflex exceptions" table that names a user need. "It looks good" is not a reason.

### Layout

| # | Pattern | Test | Script |
|---|---|---|---|
| R1 | The standard kit | 3 or more of: top bar nav, centred hero, filled button pair, row of cards. | eye |
| R2 | Hero taller than the screen | The first screen shows no content below the hero at 1440x900. | yes |
| R3 | Hero eyebrow chip | A small pill or badge above the main heading ("New", "v2 is here"). | yes |
| R4 | Eyebrow on every heading | A tracked caps label above most section headings. | yes |
| R5 | Numbered section labels | "01", "02", "03" when the content has no real order. | yes |
| R6 | Row of 3 icon cards | 3 or 4 equal boxes, each with an icon on top. | yes |
| R7 | Icon tiles | Icons inside tinted rounded squares. | yes |
| R8 | Nested cards | A bordered or shadowed box inside another one. | yes |
| R9 | Side-tab borders | A thick coloured left border on callouts or cards. | yes |
| R10 | Stock section order | Hero, logos, features, stats, testimonials, pricing, call to action band, footer. | eye |
| R11 | Signup at the end of every page | An email signup or "Ready to start?" band above every footer. | eye |
| R12 | Everything at equal weight | In a blur shot, no element stands out. Same padding on every section. | eye |
| R13 | Desktop stacked on mobile | The phone layout is the desktop layout in one column, with no new order. | eye |

### Type

| # | Pattern | Test | Script |
|---|---|---|---|
| R14 | Default face as the voice | The main face is the one a model picks when nobody chooses (see `typography.md`). | yes |
| R15 | Italic serif display | An italic serif headline, or one italic serif word in a sans headline. | yes |
| R16 | One coloured word | One word of the headline in the accent colour. | yes |
| R17 | Tracked tiny caps | Small all-caps text with wide letter spacing as decoration. | yes |
| R18 | Weak size contrast | Display less than 3x body on a marketing page, less than 1.6x on app UI. | yes |
| R19 | Mono as costume | A monospace face only to look technical. | eye |

### Colour and surface

| # | Pattern | Test | Script |
|---|---|---|---|
| R20 | Default purple | Purple, indigo or violet as the main accent. | yes |
| R21 | Gradient fill or text | A gradient on a background, a button or text. A gradient that draws a hard line (a rule, a pattern) is not a fill. Nor is a text shade on a photo: one linear gradient from one edge to transparent, in one hue (black or the ground colour), only behind the text. | yes |
| R22 | Glow and glass | Coloured shadows, neon, blur panels, blob or aurora backgrounds. | yes |
| R23 | "AI beige" | Cream paper with terracotta, or near-black with one acid accent, with no tie to the subject. | eye |
| R24 | Too many accents | More than one loud colour, or more than 4 accents in total. | yes |
| R25 | Border plus shadow | A card with a thin border and a soft wide shadow at the same time. | yes |
| R26 | Big radius everywhere | The same large radius on cards, buttons and inputs. Pill buttons without a brand reason. | yes |
| R27 | Grey body text | Body text in a muted grey. Muted is for metadata only. | yes |

### Motion and status

| # | Pattern | Test | Script |
|---|---|---|---|
| R28 | Fade-up on every section | Each section animates in on scroll. | yes |
| R29 | Pulsing dots | A pulsing or blinking dot as a "live" sign. | yes |
| R30 | Status-chip overload | More than 3 coloured chips in one view, or a chip where plain text works. | yes |
| R31 | Count-up numbers, marquees | Numbers that count up, text that scrolls on its own. | yes |
| R32 | Toast for everything | A toast for a result the user can already see in the view. | eye |

### Copy and proof

| # | Pattern | Test | Script |
|---|---|---|---|
| R33 | Hype words | Words such as unlock, elevate, seamless, supercharge, effortless (examples). | yes |
| R34 | Twin slogans | Two short parallel sentences as a headline ("Build faster. Ship smarter."). | eye |
| R35 | Contrast formula | "Not just X, it is Y" and its variants. | yes |
| R36 | Arrow after every link | An arrow glyph after each call to action. | yes |
| R37 | Fake thanks form | A contact form that shows "Thanks!" but sends nothing. | eye |
| R38 | Emoji as icons | Emoji used as icons or bullets. | yes |

### The "not AI" kit

Models now use these moves to look less generated. They became a kit of their own. Two or more
without a reason count as one Reflex hit.

| # | Pattern | Script |
|---|---|---|
| R39 | A giant edge-to-edge wordmark | yes |
| R40 | Bracketed mono labels as decoration, such as `[01]` | yes |
| R41 | Grain on everything | yes |
| R42 | Rotated cards or stickers | yes |
| R43 | Asymmetric grid with empty decorative cells | eye |
| R44 | The same "expo out" easing curve on every transition | yes |

### System

| # | Pattern | Test | Script |
|---|---|---|---|
| R45 | Value outside the system | A new colour, font, radius or component that is not in `DESIGN.md` or the house style. | yes |

### Scene

R46 and R48 only on a page with a 3D scene; R47 also on a scroll scene (`immersive.md`, section 12).
The scene rules are in `immersive.md`.

| # | Pattern | Test | Script |
|---|---|---|---|
| R46 | 3D as decoration | An object in the scene with no entry in the element map of the `scene:` block, or a scene with no `scene:` block (a turning logo, particles, a globe that shows no data). | yes (list the named scene objects and compare with the map), eye (what an object shows) |
| R47 | Scroll hijack | Native scroll speed or direction is replaced: the page cancels wheel or touch scroll, or uses a scroll-smoothing script, or Space, Page Down and the arrow keys stop scrolling (that last one is also F3). A scroll lock counts when it has no visible close control or stays after its menu closes. A scene that follows native scroll is fine. CSS scroll snapping: `immersive.md`, section 12, item 4. | yes |
| R48 | Loader before text | With the scene's files blocked or slowed, the chapter text is not visible, or is covered by the loader, before the scene finishes. | yes |

### Surface and size

| # | Pattern | Test | Script |
|---|---|---|---|
| R49 | Outline and hard shadow | A border of 2 px or more (the value in the code, before screen scaling) together with a shadow with blur 0 and an offset of 2 px or more, on two or more elements. | yes |
| R50 | Props without information | Tape, pins, clips, stamps, torn edges, stickers, instant-photo frames or scribbles that carry no information. Test: remove it. If the reader loses no fact and no action, it carries none. A stamp that shows the real status of an order stays. | eye |
| R51 | Too many faces | Text in more than three font families. Count the family that renders, not weights or fallbacks. Icon fonts and code samples do not count. | yes |
| R52 | Tiny text | More than 10 percent of the visible text elements are under 12 px. | yes |

### Page and copy

On every page. R58 has its own scope in its test.

| # | Pattern | Test | Script |
|---|---|---|---|
| R53 | Hairlines as structure | Rules of 1 px carry the layout: between 3 or more sibling sections or cards on the first two screens, under labels, or around images. Rows of a table or a list and form fields do not count. | yes |
| R54 | Thin serif display | The main headings in a serif at weight 300 or lighter. | yes |
| R55 | Callout labels | Text in boxes with leader lines to spots on a photo or drawing, or a small second line under each label. | eye |
| R56 | Puns and own slogans | A pun, wordplay or slogan in the copy that the client did not write. One that the brief quotes from the client, or a "Proof we have" line that the user confirmed, does not count. A line with no source: ask the user. | eye |
| R57 | Scroll cue | An element near the bottom of the first screen that tells the reader to go on: a bouncing arrow, a mouse icon, a painted arrow, a "scroll" label, or a dashed line that is animated or labelled as a cue. | yes (code), eye (in an image) |
| R58 | Visible page switch | Only on a scroll scene or a site that swaps pages without a reload: between two pages the screen goes blank, the scrollbar width jumps, or the main photo reloads. | yes (code: neither `overflow-y: scroll` nor `scrollbar-gutter: stable` on the element that scrolls (`html`, `body` or the page's own scroller), or the main photo element is replaced on a swap), eye (a blank screen) |

**Instead.** These items, and their neighbours, came out of one redesign. What replaced each one:
- Quiet editorial look: a premise from the client's own material, for example their own photo with
  the words set into it.
- R53, R55: words set into the scene itself; everything else is plain text.
- R56: plain, factual copy.
- Claims you cannot prove (a role, an employer, a prize badge, a count): F5.
- R57 on a scroll scene: the motion itself shows that there is more.
- R58, a crossfade between full-screen photos, a transition in steps with holds, blurred or empty
  sides on a wide screen: `immersive.md`, section 12.
- A third-party font host, or last project's font pairing: `typography.md`.

## Stock looks

A stock look is a whole look that models fall back to. Page after page gets it, whatever the subject
is. Removing its signs one by one leaves the same page with less on it.

| Look | Anchor | Other signs |
|---|---|---|
| Standard page | R1 | R3, R4, R6, R7, R16, R34 |
| Dark glow | R22 on a dark background, or R23 (near-black) | R16, R20, R21, R26, R28*, R29* |
| Toy | R42 or R49 | R24, R38, R50, R51* |
| Printed paper | R23 (cream), R41 or R50 | R5, R15, R17, R19, R40 |
| Quiet editorial | R54 on an off-white or warm-white page (not pure white, HSL lightness 90 percent or more) | R12, R17, R27, R53, R55 |

`*`: a still screenshot cannot show it. Read the code, or let the lead check it in the browser.

**Count.**
- A page has the look with three or more different signs of one row on the first screen, at least one
  of them an anchor. Three signs without an anchor are separate Reflex hits, not a look.
- The first screen is what shows without scrolling at 1440x900 or at 375x812. One of the two widths is
  enough. Without screenshots, count what the code puts there, and say so.
- Every part that you count must show on the first screen. R1 needs three of its four parts there.
- Each id counts once, also with many elements. One id may count in two looks. R42 counts here also
  when it is alone in the "not AI" kit.
- A row of cards that R1 already counts is not also R6. A chip above the main heading is R3, not also
  R4. A prop that counts as R50 is not also R42, however it is tilted.
- R42 counts any tilt that you can see.
- R24 counts colours of the interface, not those inside a photo or an illustration. Loud is judged by
  eye: name the colour values.
- The dark, cream or off-white background of an anchor is judged by eye: name its colour value.
- A page that has two looks: name the one with more signs, and the other in the same line.
- A sign you cannot show is "not shown" and does not count. A reviewer passes it to the lead.

**Report.** One finding in the Reflex tier, never Floor: the name of the look, and each sign in plain
words with its id in brackets. Do not report those signs again, on their own row or in the "not AI"
kit.

**Fix.** Another direction, not the removal of signs.
- In step 4: replace that direction before the user sees it, at most twice. Then show it, and name
  the look.
- In step 6: the user picked this direction. Stop the loop and ask: keep it, or a new direction.

**Closed by the user.** The user asks for the look in their own typed message, or picks it there after
you named it: that is the written reason. Write it in "Reflex exceptions". The finding is closed, also
for the signs you named.

**House style.** Its own choices are never a sign. Count only new or changed code, and never restyle.
One exception: the user asks if a screen looks generated. Then count every sign on the first screen,
and name the look as information: no finding, no rank, no change.

## Finish

| # | Rule | Test | Script |
|---|---|---|---|
| P1 | Line length | Body text 45 to 75 characters per line. | yes |
| P2 | Line height | Body 1.45 to 1.6. Headings 1.05 to 1.2. | yes |
| P3 | Heading wrap | Headings have no single word on the last line. | yes |
| P4 | Alignment | Related left edges sit within 2px of each other. | yes |
| P5 | Spacing on the scale | Every gap is a multiple of the base unit. | yes |
| P6 | Space follows meaning | Space between groups is larger than space inside a group. | eye |
| P7 | One primary action per view | A second action is a text link, not a second filled button. | eye |
| P8 | Concrete labels | Navigation and buttons name what happens ("See prices", not "Learn more"). | eye |
| P9 | Image sizes | Images have width and height set. Below-the-fold images load lazily. | yes |
| P10 | Fonts loaded | Every face the screen uses is loaded. No unused font declarations. | yes |
| P11 | Tabular numbers | Numbers in tables and prices line up. | yes |
| P12 | Share image | The page has a share image in the current style. | yes |
| P13 | Dark theme on purpose | A dark theme exists only when asked for, with its own contrast check. | eye |
| P14 | Helpful errors | Each error says what went wrong and what to do next. | eye |

## How to use the result

1. Count Floor failures. One or more: fix before anything else.
2. Look for a stock look.
3. List the Reflex hits that are left. For each: write a reason that names a user need, or remove it. One instance means
   the whole class: when the user names one tic, remove every instance.
4. Pick the cheap Finish items. Leave the rest in the report.
