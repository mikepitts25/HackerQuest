# Art and sound sources

The [Platform 4B recording and artwork notes](undercity/sources.md) cover the seven new art sheets, five songs, three ambient loops and ten sound effects for the subway and surrounding streets. [Explore the city and play the records](undercity/index.html).

## Illustration

The raster sources below were made for this game with the built-in ImageGen tool. The new in-game art served as the reference for subsequent images. [Print](../../scripts/nightline/print.gd) maps the portraits, objects and environments to bounded regions. The endings use a separate three-panel atlas. Keep the existing row order and gutters when revising a sheet.

The [wordmark](../../assets/nightline/wordmark.svg) and [launcher icon](../../assets/nightline/bell.svg) are original vector drawings. [Launch artwork](../../tools/render_launch_marks.gd) renders the native 2× and 3× PNGs. The 3D operator, companion, transit lamps, stop furniture, train, street dressing and Trunk are built with Godot meshes, articulated nodes, shaders and instancing in [scripts/nightline](../../scripts/nightline). The existing city, NPC animation rigs and props are still part of the project.

### Extra Life

[Arcade marquee](../../assets/nightline/arcade.png) appears when you step up to a cabinet at the rebuilt fifth station.

```text
Use case: illustration-story. Draw a single magnificent full-bleed LANDSCAPE 3:2 scene for the title image of a secret arcade challenge in an original game. One complete painting all the way to every edge. No grid, no panels. I attached an atlas from the same game as a reference ONLY for ink drawing, color, mood, setting and bespoke atmosphere. DO NOT repeat any of those locations, and NO grid.
At night on the edge of a neon blue harbor in the rain, under the shelter of a shop awning in an older city district, a vintage upright arcade cabinet glows in the center, seen three-quarter from below at dramatic close range. It has a rich deep violet boxy enclosure with hard vermilion bevels and bold yellow side-stripe graphics, a huge red ball joystick, three colorful round buttons and a magenta glowing marquee showing a single gold winged star shape. A beautiful big stylized luminous turquoise pixel art jellyfish floats on the curved dark CRT screen. In the mid-distance a whole row of old cabinets becomes pink and cyan neon silhouettes on the left. On the right side is a gap under the awning opening onto a deep rain-veiled electric blue harbor skyline. A small fluffy black cat with a glowing gold bell collar is in silhouette resting beside the joystick looking at the glowing jellyfish. Behind it are hanging power cables, reflections on wet concrete, a paper lantern or two, low glowing buildings across the frozen indigo night. Small puddles of reflected magenta. A little worn, alive and lovingly maintained. No people.
Extreme care on the composition. Clear graphic retrofuturistic inked silhouette of the cabinet fills center height in a beautiful cinematic landscape with a huge and very readable star and turquoise jellyfish CRT, tactile joystick center front, cat at right. Rich midnight marine blues, hot pink, blazing gold and mint light. Original exquisite Japanese graphic novel illustration, painterly screenprinted grain with bold dark navy inked shadows, intricate, lived in, strong rim lighting. Scene only. Absolutely no titles, no text, captions, numbers or letters or typographic shapes whatsoever on cabinet or elsewhere. No borders or collage.
```

### The pawn shop

[gear.png](../../assets/nightline/gear.png) and [stock.png](../../assets/nightline/stock.png) · 1254x1254 each. The gear sheet used [keepsakes.png](../../assets/nightline/keepsakes.png) as a reference. The second page used the first as its reference. [Product](../../scripts/nightline/product.gd) maps all 32 items by stable ID.

<details>
<summary>Gear prompt</summary>

```text
Use case: illustration-story. Create a PRODUCTION GAME ITEM ATLAS, square 1:1, an EXACT FOUR BY FOUR GRID, 4 columns, 4 rows, sixteen distinct gorgeous little still life illustrations. Use the reference for the same detailed hard-inked screenprinted painterly cel illustration style, palette, rich lighting, composition and backdrop ONLY. IMPORTANT the reference only has 3 rows. The new image must have 4 columns and 4 rows. Whole objects visible, one per square, centered, fills 78 percent of own cell. Dark navy surface with a tiny reflection underneath, blurred city lights and light drizzle in every cell. Each object is a close-up retrofuturistic INVENTION in a rain-lashed electric harbor, fine expressive black linework, vivid color, glowing mint, fire red, bright gold, intense warm amber highlights from upper left and cold turquoise rimlight from right on wet metal. Simple distinct silhouettes readable even as small icons. EXACTLY 16 pictures of equal size, perfectly regular flush contact sheet, no borders, no human beings or hands, no letters, digits, symbols resembling text, captions, writing or words of any kind.
ROW ONE, LEFT to RIGHT: 1) little battered retro green handheld electronic console with amber display and orange keys, a cable at one side; 2) angular heavy hazard yellow electronics deck with twin black fans and chrome handle; 3) futuristic deep red electronic cylinder with glowing orange concentric optical rings at front, black vents and two metal legs; 4) angular narrow orange keyboard deck with a sharp lightning bolt design and a bright cyan display.
ROW TWO, LEFT to RIGHT: 5) mysterious slender yellow/gold pen stylus tipped with an intense cyan crystal point, resting diagonally across a little amber ticket reader; 6) bright teal circular cable reel and two brass plugs; 7) premium white angular folding workstation with two thin bright blue hologram screens in the shape of wings; 8) glossy dark purple electronic deck with a bright magenta holographic eye rising above it.
ROW THREE, LEFT to RIGHT: 9) transcendent legendary device, luminous gold stylus over small metallic black box, with a bright glowing turquoise JELLYFISH of light projected above it; 10) thick orange triangular badge shaped like a medieval shield with white honeycomb lights; 11) glacier blue shield-shaped crystal with icy facets, silver trim; 12) scary heavy angular shield-shaped black armor plate with a striking RED glowing V.
ROW FOUR, LEFT to RIGHT: 13) curved red and ivory cybernetic sports ear cuff with orange glow; 14) gold neural coprocessor microchip with luminous green core and wires; 15) glowing purple translucent cybernetic eye with chrome trailing wire ribbons; 16) worn vintage open ivory laptop with teal jellyfish on the screen.
Keep the squares exactly aligned. Strict 4 columns x 4 rows. No titles.
```
</details>

<details>
<summary>Upgrades and supplies prompt</summary>

```text
Use case: illustration-story. The second page of an existing PROFESSIONAL GAME ITEM ATLAS. Keep EXACTLY the attached picture's square aspect ratio, consistent FOUR BY FOUR GRID, 4 columns, 4 rows, sixteen distinct gorgeous little still life illustrations. All items are different from the first sheet. Reference is for exact layout, scale and same detailed hard-inked screenprinted painterly cel illustration style, palette, rich lighting, composition and backdrop ONLY. Whole objects visible, one per square, centered, fills 78 percent of own cell. Dark navy surface with a tiny reflection underneath, blurred city lights and light drizzle in every cell. Each object is a close-up retrofuturistic INVENTION in a rain-lashed electric harbor, fine expressive black linework, vivid color, glowing mint, fire red, bright gold, intense warm amber highlights from upper left and cold turquoise rimlight from right on wet metal. Simple distinct silhouettes readable even as small icons. EXACTLY 16 pictures of equal size, perfectly regular flush contact sheet, no borders, no human beings or hands, no letters, digits, symbols resembling text, captions, writing or words of any kind.
ROW ONE, LEFT to RIGHT: 1) Trade orange and silver chunky rechargeable battery with a yellow lightning bolt; 2) Small blue rectangular radio transceiver with two V-shaped aerials and orange indicator lights; 3) red and yellow striped skateboard deck hovering slightly over surface with two prop fans underneath, no wheels; 4) angular photonic maglev surfboard, white and silver hard metal with brilliant violet and cyan glow underneath, no wheels.
ROW TWO, LEFT to RIGHT: 5) Large green computer memory stick with black chips, bright gold contact row; 6) a violet holographic globe with bright gold orbits emanates from a dark purple ID card; 7) three ivory screens arch around a small cozy computer desk, all screens show an amber sunset; 8) blue tower computer with a large softly glowing orange cooling fan.
ROW THREE, LEFT to RIGHT: 9) stacked tall black server cabinet with many green glowing rows; 10) extraordinary luminous cyan-blue quantum cube processor with golden angular circuit frame; 11) steaming bowl of delicious ramen and egg with red chopsticks; 12) golden yellow energy drink can with a dramatic red sun shape on it.
ROW FOUR, LEFT to RIGHT: 13) two half-blue half-white capsules beside a small cobalt bottle with a white cap; 14) a red electronic data cartridge with a bright yellow starburst decal and slots, retro game item; 15) teal-green repair kit box with a bright white wrench emblem and brown leather carry handle; 16) peculiar silver and purple glass potion bottle full of ethereal purple glowing fog spilling over the top, twisty plume.
Keep the squares exactly aligned. Strict 4 columns x 4 rows. No titles.
```
</details>

### Night work

[trades.png](../../assets/nightline/trades.png) · 1536x1024. The reference was [stations.png](../../assets/nightline/stations.png).

<details>
<summary>Generation prompt</summary>

```text
Use case: illustration-story. A new landscape 3:2 production game atlas containing exactly SIX distinct wide panoramic narrative backgrounds arranged in a precise regular GRID of TWO columns by THREE rows. Each horizontal cell thus has a wide 2.25:1 ratio. All six rectangles must be identically sized with straight boundaries, meet edge to edge, no gutters, no writing or letters, borders, captions, titles, interface or numerals. Use the attached illustration ONLY for its 2x3 layout and beautiful ink drawing, color, mood, setting and bespoke atmosphere. All six illustrations show different kinds of NIGHT JOBS in a rain-lashed ocean city. New compositions, do not repeat or depict any places in the reference. Original exquisite Japanese graphic novel illustrations of rainy ocean-city districts at midnight, screenprinted grain with bold deep navy inked shadows, intricate, lived in, retrofuturistic with strong lighting, terrifically composed as six different evocative shots. High contrast warm orange glows and bright turquoise reflections, readable even tiny. Use each entire panoramic frame. Keep important action in middle 60% vertically.
TOP LEFT picture: Inside a cozy electronics repair kiosk counter in the rain at midnight, worn little warm ivory retro laptop with a beautiful softly glowing mint jellyfish on screen sits open in foreground, orange cup of coffee, keyboard, racks of technology behind, warm desk lamps, rain streaming outside on the right. TOP RIGHT picture: A courier's handlebars and a weathered metal bicycle basket with a parcel wrapped in wax paper tied with red string inside. First person point of view, looking into a windy neon-lit back street in the rain. No people.
MIDDLE LEFT picture: Extreme close-up of an analog telephone switchboard with heavy golden yellow and vermilion curving patch cords and rows of sockets, small round mint indicator lamps, mesmerizing and stylish. MIDDLE RIGHT picture: An opened-up worn turquoise electronics console with its copper internals and a big cooling fan, lit by a warm gold work lamp, one large analog dial with a red needle, screwdriver and needle nose pliers, parts on workbench.
BOTTOM LEFT picture: A giant orderly wall of a retrofuturistic archive of small rows of old deep teal library file drawers with glowing tabs. In center one drawer has slid half open to reveal a stack of vertical colorful luminous cassette cartridges within. Light pours from it. BOTTOM RIGHT picture: A security robot on guard, massive barrel chest with broad shoulder armor, short periscope head with glowing red horizontal beam, standing behind a small bright steel case on a rainy pier under a floodlight. Ominous. No humans. No typography or digits anywhere. STRICT 2 columns x 3 rows.
```
</details>

### Night Signal

The [current title painting](../../assets/nightline/night_signal.png) (941 × 1672) was created for HackerQuest with the built-in ImageGen tool. The [poster shader](../../assets/nightline/poster.gdshader) keeps the train, operator and jellyfish in proportion on phones and tablets. The [wordmark shader](../../assets/nightline/wordmark.gdshader) colors the existing vector letters and reflects a single streak across them on entry. Reduce Motion skips the reflection.

The [24 line icons](../../assets/ui/line_icons.svg) are original SVG drawings. The [signal artwork helpers](../../scripts/ui/signal_art.gd) take square regions from this sheet and tint them in the game. The [movement stick](../../assets/ui/movement_stick.svg) has two rows for idle and active, each with a separate base and movable knob. The [ticket panels](../../scripts/ui/rail_plate.gd) draw the face, borders, glow and hatching in a single indexed surface. The [paper pattern](../../assets/nightline/backplane.gdshader) is procedural and static.

<details>
<summary>Generation prompt</summary>

```text
Use case: illustration-story. A single completely textless ultra-premium tall 9:16 portrait full bleed title screen painting for an original cyberpunk adventure game about intercepting a lost train's distress signal. No layout or lettering. Stunning hand inked cel animation key art with decisive graphic dark ink contours, intricate luminous details and tactile offset print grain; midnight indigo and electric violet shadows, vivid hot pink reflected neon, searing cyan light, one bold yellow coat. Very distinct dynamic perspective and powerful iconic silhouettes like a collector's edition Japanese science fiction comic cover, intimate and awe-struck. Rain whips diagonally across a deserted wet elevated rail platform looking out across a yearning city of high rises over flooded canals. On the right foreground in three quarter back view, an iconic lone young ADULT operator in a vivid oversized canary yellow hooded technical raincoat, hood up with a pair of huge black round radio headphones over hood with a glowing cyan ring, a strapped black portable radio with antenna on the back of their coat. Standing still listening and looking out; face hidden. A small black cat with a glowing collar sits to the left of the operator. On the left at waist height a red and ivory old commuter train with two brilliant headlights and long amber window streaks arrives out of the distance at a diagonal toward us. Behind them the focal point is ONE GIANT ethereal translucent glowing electric cyan jellyfish of light hovering above the towers, a delicate hot pink neural heart inside its bell, beautiful winding fiber optic tendrils trailing all the way down into the city. Marvelous contrast of monumental and human, cyan and hot pink reflections in puddles, midnight rain, industrial cables and distant apartment lights, occasional glowing abstract geometry on billboards. Crisp strong shapes easy to read on a phone.
Very important layout for title to be added later: leave the TOP 28% of this vertical painting as very dark quiet deep night blue purple stormy sky with just rain and very subtle hints of distant city on the edges. Jellyfish centered slightly left, luminous bell spans 48% of image width from 31% down to 46% down the painting. Top of yellow hood at 52% down, train and cat in lower middle section, cat head at 69%. All visual storytelling in middle 50 percent vertically. Bottom 21% is deep dark shadowy ink with minimal reflections for our future buttons. Art only. NO words, no lettering or digits anywhere including on coat or train, no title, no logo, no interface, no borders or frame, no collage. Avoid photorealism and 3D.
```
</details>

### Earlier title illustration

[harbor.png, retired after build 6](https://github.com/mikepitts25/HackerQuest/blob/d068d92000fd602608846151a449e3348ccdb5c5/assets/nightline/harbor.png) · 941x1672

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A finished, textless, breathtaking vertical 9:16 key illustration to fill the whole screen for an original independent narrative video game set in a flooded cyberpunk city. Graphic bold hand-inked animation cel art with painterly screenprinted lighting, subtle worn print grain, very rich dark petroleum navy shadows, turquoise glow and a few luminous vermilion and gold highlights, sharp silhouette design. Evoke a rare deluxe Japanese science fiction comic cover. No typography, letters, logos, numerals, words, borders, panels, graphics, interface, or typography-like marks. Full bleed.
Composition very specific: viewed from a rainy rooftop gantry. Centered in the middle distance hovers ONE enormous ethereal luminous electric turquoise JELLYFISH of light with an intricate translucent bell and long luminous fiber optic filaments rooted between the highrises, its top edge around 29% below top, its bell around 39%. It takes up half the width. Dramatic towers with small warm apartment lights, vibrant weathered luminous signs with pictograms and aerial wires recede in mist, around a ribbon of water reflecting their lights. In foreground slightly right of center, around 63% height, an iconic lone young ADULT operator with back towards us, wearing an oversize bright saffron yellow hooded technical raincoat with black patch on back, messenger satchel with a vivid vermilion strap, listening to a pocket radio. A little black cat with a glowing collar sits next to them looking up. The hood is between 50 and 55 percent from the top. Silhouette against reflections, a personal and lonely moment of wonder and danger, light rain in the wind. Strong sense of scale.
IMPORTANT layout: Leave the upper quarter of the picture as uninterrupted dark inky navy evening sky and mist with very faint rain, no sun, no jellyfish or bright objects that high; our designers place the title there later. Bottom 22% is very dark foreground shadow on gantry with only minimal reflections for buttons later. Center all the narrative, intricate illustration detail, light and characters in middle 55% of the height. No text. Avoid 3D render and photorealism.
```
</details>

### Pix, the Trunk and the R10T crew

[cast.png](../../assets/nightline/cast.png) · 1254x1254

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A square 1:1, precise 3 by 3 (nine equal squares) contact sheet of NINE completely original finished portraits for a narrative game set in a flooded harbor at night. Use the reference solely for matching the exquisite illustrated, inked Japanese graphic novel style, textures, and deep petrol navy, warm saffron, luminous turquoise, vermilion palette. 3 columns exactly the same width, 3 rows exactly the same height. Entire sheet has NO gutters, letters, text, glyphs, logos, markings, frames, or white borders. Each panel is an independent, very dramatic, collectible close-up of one different ADULT character in dynamic 3/4 view with an intense emotion, strong shapes, an iconic silhouette and masterful drawn linework, cel-shaded graphic shadows, fine highlights and subtle halftone. Keep all faces entirely inside their squares and near each cell's center. Very important, will cut apart into 9 tiles! All nine panels have individual simple painterly abstract rainy backgrounds with a bold halo of light implying neon.
Top row: LEFT: Pix, charming resourceful female mechanic with violet bob hair, freckles, two little luminous antennae on black beanie, cheeky hopeful half-smile, orange headphones and indigo workwear, cyan background. CENTER: R10T, intimidating beautiful male rival, a messy brilliant magenta short mohawk with shaved side, olive skin, luminous cyan implant across his temple, dark teal tech jacket, smirk, magenta backlight. RIGHT: final entity, a terrifying huge luminous turquoise and ivory bioluminescent jellyfish with a red star burning in its neural core and long translucent fiber tendrils framed by towering shadowy buildings.
Middle row: LEFT: a heavyweight bouncer with warm brown skin, crew cut, red sports jacket, chunky vermilion jaw guard, huge crooked grin. CENTER: hacker in a pointed orange mechanical jackal helmet with angular snout and fierce glowing eyes, black leathers. RIGHT: intimidating older woman with a sharp grey undercut, tattoo, purple mirrored scope over one eye, bulky tunnel running armor, amber backlight.
Bottom row: LEFT: ruthless male CEO with slicked-back silver hair, ebony skin, fine gold glasses and a crisp white suit, icy blue backlight. CENTER: a violet phantasm with a digital veil of vertical beaded LEDs hiding her features, two glowing eyes in the darkness, violet halo. RIGHT: a menacing hulking vintage copper deep-sea diver in a worn round black copper helmet with three mint green glowing round optics and breather hoses, turquoise bioluminescence.
All 9 should have beautifully different facial features, cinematic, high contrast and expressive. Game-ready atlas.
```
</details>

### Six stops, train windows, backgrounds and wet pavement

[stations.png](../../assets/nightline/stations.png) · 1536x1024

<details>
<summary>Generation prompt</summary>

```text
Use case: illustration-story. Create a landscape 3:2 production game atlas containing exactly SIX distinct wide panoramic narrative backgrounds arranged in a precise regular GRID of TWO columns by THREE rows. Each horizontal cell thus has a wide 2.25:1 ratio. All six rectangles must be identically sized with straight boundaries, meet edge to edge, no gutters, no writing or letters, borders, captions, titles, interface or numerals. Use the attached illustration ONLY for its beautiful ink drawing, color, mood, setting and bespoke atmosphere. All six scenic illustrations tell the story of one lost subway train. Original exquisite Japanese graphic novel illustrations of rainy ocean-city districts at midnight, screenprinted grain with bold deep navy inked shadows, intricate, lived in, retrofuturistic with strong lighting, terrifically composed as six different evocative establishing shots. High contrast, readable even tiny. Use each entire panoramic frame. Keep important action in middle 60% vertically.
TOP LEFT picture: Iconic red and cream retro electric subway train, curved nose left with glowing circular headlights just pulling into an empty midnight station platform in pouring rain, a distant city, catenary wires and turquoise reflections, sense of mystery. TOP RIGHT picture: Densely packed night market street of little food stalls strung with bright spherical vermilion and gold paper lanterns overflowing with delicious steam, a few dark little people, dark turquoise canal, rain.
MIDDLE LEFT picture: Down INTO a deep flooded round train tunnel, first person, tracks lead into a tiny glowing teal jellyfish, orange emergency lights reflect in black water, cables, abandoned umbrella. MIDDLE RIGHT picture: monumental corporate tower from the base looking straight up into an avenue of severe glass white skyscrapers with cold aqua lights, cinematic, high in mist is a single luminous red warning beacon.
BOTTOM LEFT picture: inside hacker cafe, violet neon and cyan, cozy stacks of glowing vintage CRT monitors and hanging wires, steaming ramen, little black cat sitting atop a monitor with a gold collar is focal point. BOTTOM RIGHT picture: Underwater. A beautiful submerged red and cream subway carriage seen from outside, windows glow warm gold underwater, beautiful tiny bioluminescent jellyfish drifting overhead in the dark blue water, rays of light and a feeling of hope. Do not depict the protagonist. STRICT 2 columns x 3 rows.
```
</details>

### Encounters, Oracle, Ozark and Fathom

[street.png](../../assets/nightline/street.png) · 1254x1254

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A square 1:1, precise 3 by 3 (nine equal squares) contact sheet of NINE completely original finished portraits for a narrative game set in a flooded harbor at night. Use the reference solely for matching the exquisite illustrated, inked Japanese graphic novel style, textures, and deep petrol navy, warm saffron, luminous turquoise, vermilion palette. 3 columns exactly the same width, 3 rows exactly the same height. Entire sheet has NO gutters, letters, text, glyphs, logos, markings, frames, or white borders. Each panel is an independent, very dramatic, collectible close-up of one different ADULT character in dynamic 3/4 view with an intense emotion, strong shapes, an iconic silhouette and masterful drawn linework, cel-shaded graphic shadows, fine highlights and subtle halftone. Keep all faces entirely inside their squares and near each cell's center. Very important, will cut apart into 9 tiles! All nine panels have individual simple painterly abstract rainy backgrounds with a bold halo of light implying neon.
New cast sheet for the SAME game. Use the reference solely for matching the square 3x3 format, art direction and color grading. Do NOT repeat any of the characters in the reference. All faces should be centered, have their eyes around 45 percent of each tile height and read clearly at small size. Cut no face off. New cast, arranged like this, without visible names:
Top row LEFT an impish ADULT street gamer in a lime green hood, a puckish grin with little gold tooth cap, big round translucent yellow glasses catching the light. Top MIDDLE an athletic fast-moving Black woman in a burnt orange street jacket with electric blue luminous in-ear listening devices, detailed braids sweeping across background. Top RIGHT imposing futuristic transit officer in imposing white ceramic plated helmet with one horizontal glaring red luminous band, dark blue military coat with raised collar and powerful red rim light.
Middle row LEFT dark blue angular floating patrol robot with one single large industrial amber camera eye and rotating drone blades against the night. Middle MIDDLE an eerie midnight-blue abstract cyber sentinel face of jagged translucent blue ice crystal shards with electric pale-blue cracks, purple forehead spike. Middle RIGHT a very large guardian of a drowned archive, incredible baroque oxidized bronze and emerald heavy deep-sea diving helmet, three round bubbles of luminous gold visors, lit from below, small rising bubbles.
Bottom row LEFT Oracle, an elderly elegant mysterious Korean woman dressed in an extravagant high-collared dark violet silk coat, silver white hair wound into a halo, angular purple luminous transparent lens over one eye. Bottom MIDDLE Ozark, a grizzled older rugged white male salvage merchant with leathery skin and reddish thick beard, knitted orange docker cap, brass goggles shoved up onto his forehead, smirking. Bottom RIGHT Fathom, young adult brown-skinned woman rescue diver with windswept short curls of jet black hair, neon cyan zipped wetsuit, lifted diving mask pushed up on her head, dew on her face, wide alert eyes and a ray of aqua and orange light across her face.
Top professional serialization quality, crisp and flat, cel painted, clean varied colored backlights. No typography or frame of any kind.
```
</details>

### Lost property and passenger memories

[keepsakes.png](../../assets/nightline/keepsakes.png) · 1254x1254

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A 1:1 square precision contact sheet of nine separate vivid small still life illustrations of lost objects from the last train, for a narrative game set in a flooded harbor. It is an exact 3x3 grid of equally sized perfect square illustrations touching seamlessly with NO gutters, border bars or seams. Each item lives against a blurred, dark petroleum blue, rainy, lightly reflective surface. Wonderful Japanese graphic novel style matching this reference artwork, lovely bold hand-inked contours, screenprint grain, hard blocky cel shading, warm golden saffron lighting at top left and bright cyan rim light. Strong silhouettes, simple and striking at small scale. Center each object in its own cell, generous padding on every edge, no object crosses the boundaries. Entire grid is edge to edge, no border. No human people or faces, no words no lettering no text no numerals.
Top row LEFT: a single worn old brass railway conductor's pliers-style hole punch resting on one red blank paper train ticket. Top CENTER: one cream and red tin bento box of steaming golden rice with chopsticks, lid partly open. Top RIGHT: a bright vermilion red medical first aid case with a white cross and loop handle.
Middle row LEFT: thin round wire gold reading glasses with water droplets on the lenses. Middle CENTER: a futuristic dark metallic mechanical ear-shaped hearing implant with turquoise glowing wires coming out and coiling beside it. Middle RIGHT: a little handmade folded bright yellow origami paper boat casting a warm yellow reflection under it.
Bottom row LEFT: an oversized woolly knitted purple mitten with a white knitted star on the back of the hand. Bottom CENTER: an old brass pocket compass with luminous jade glass face and red needle. Bottom RIGHT: a small pale blue ceramic cat food bowl decorated with a single big white paw print, full of kibble.
Quality game sprite atlas, exactly three rows with perfectly equal heights, three columns with perfectly equal widths, fill each cell with atmosphere, no distracting environmental details, lots of contrast. Make each object recognizable and appealing.
```
</details>

### Apartment windows

[bay.png, retired after build 6](https://github.com/mikepitts25/HackerQuest/blob/d068d92000fd602608846151a449e3348ccdb5c5/assets/nightline/bay.png) · 1774x887

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A single finished WIDE 2:1 horizontal panoramic background plate for the original game in this style. Keep the same beautiful inked Japanese graphic novel linework, screen-printed warm saffron and turquoise lights and deep petrol navy, quiet vermilion highlights, minute details and tactile rain streaks. It is the view out over the bay at 2 am from a sixth-floor hideout ABOVE the rooftops in the same flooded city. From the far left to far right fill the entire canvas with an expansive harbor skyline over black water, distant structures and apartment windows in between dark rain-soaked wharves. A distant elevated red electric train curves on a viaduct around the water at center-left. Warm paper lights on boats and a reflected path of glimmers receding on the water. A small ghostlike, luminous cyan jellyfish hovering above the skyline at upper right. Use delicate layerings of fog and haze, long beams and moody negative space giving a wonderful depth to the city. Skyline at mid-height. Stunning detailed, professionally color-graded, inked background for a game. It should look beautiful even cropped into thirds. Absolutely NO cabin, foreground obstructions, framing or window frame, no people, no faces, no cat, no central character, no readable text or writing, no logos, no borders or black bars. Only the distant view all the way to the edges.
```
</details>

### Residents, passengers and Null

[locals.png](../../assets/nightline/locals.png) · 1254x1254

<details>
<summary>Generation prompt</summary>

```text
Use case: stylized-concept. A 1:1 square production-quality sprite atlas of NINE completely new character portraits for the same narrative game. Match the vibrant hand inked Japanese graphic novel style, line weights, textures and petrol navy shadows, saffron amber, vermilion and luminous jade lighting of the reference. These are OTHER residents of this city. Individual portraits head and shoulders, vivid and distinct silhouettes, cinematic storytelling faces, attractive hand-rendered details, colorful halos. Perfectly align in exactly 3 columns and 3 rows. Each of the 9 cells is the same size, a perfect square, painted right to all edges of its square, no gaps, no borders, no gridlines, no text or numerals, no logos or readable symbols. Do not copy any of the reference characters. Every person is an adult.
TOP ROW. LEFT: a cheerful clean shaven young man, deep brown skin, tousled black curls with orange streak at crown, golden orange vintage ski goggles with glowing orange lens covering his eyes, huge grin, orange mechanic jacket. CENTER: grizzled older Black male retired detective with short grey beard, blue and black fedora hat, dark navy collared trench coat and watchful eyes, city night. RIGHT: sharp feminine pale face framed by wine-purple hooded waterproof jacket, straight silver bangs, a nose ring, crooked smile, magenta lights.
MIDDLE ROW. LEFT: androgynous young adult corporate tech with short slick platinum hair, glowing horizontal cyan rectangular cyber-visor completely covers eyes, cool white armored jacket with hard high collar. CENTER: friendly, stocky Latino parts dealer with curly black hair, thick handlebar moustache, goggles up above forehead, orange overalls, grease smudges on cheeks. RIGHT: fierce elegant middle-aged Black woman street fitness mentor, long white box braids pulled back in a high ponytail, small gold hoop earrings, turquoise zip-up track jacket, wise smiling expression.
BOTTOM ROW. LEFT: weathered, kind, elderly female railway conductor with red and gold railway peaked hat, silver grey curls, tired eyes, red coat, lanterns at night. CENTER: beautiful thoughtful young adult woman around 25, warm brown skin, large expressive dark brown eyes, shoulder-length dark violet hair, a yellow paper boat hairclip, the sun reflected on wet cheeks, wearing a pale sky blue rain jacket, seen through the train window. RIGHT: portrait of a cute black cat with realistic feline head proportions, curious round golden yellow eyes, small red collar with little gold bell seated in front of a glowing jade vintage monitor in a cyberpunk apartment.
Make each square at precisely one third of the width and one third of the height. Luminous highlights, handsome moody night thriller aesthetic throughout.
```
</details>

### Three final frames

[endings.png](../../assets/nightline/endings.png) · 1024x1536

<details>
<summary>Generation prompt</summary>

```text
Make a single PORTRAIT 1024 x 1536 art asset for our original game "Night Line". Three COMPLETELY DIFFERENT full-bleed, equally tall cinematic panorama illustrations stacked vertically. Precisely one column and 3 equal rows. Each horizontal frame ratio 2:1, extends all the way to each edge, hard cuts at 1/3 and 2/3 image height. NO borders, NO gutters. These are three alternate ending cards that will be cut up. Not a poster. No letters, no words, no marks or lettering whatsoever. Match the richly atmospheric rain-soaked hand-inked graphic novel art direction of the three references: intricate energetic ink hatching, grainy printed color, glowing screenprint halation, jewel-like aquamarine against navy shadows, incandescent red train. Expressive faces and natural human hands. The first reference features Pix (portrait top left only), second and third show this city's geography. Draw no other reference characters, only the ones specified. In each picture keep important figures central for crops.
TOP THIRD: triumphant 'All stations' ending. At the window of a red harbor tram at dawn, Pix (grown woman with wild purple hair, black knit hat with two thin glowing antennae, orange headphones) seen in profile on our left, laughs with tears, presses her hand to the glass. Her older sister on the opposite side of glass on our right (adult, long dark purple hair, no hat, pale warm jacket) is laughing too, returning that gesture palm to palm. The sister is a glowing cyan holographic passenger held together with sparkling water droplets. Two faces close up with one clear hand gesture between. She has come home. First gold sunlight hits their faces. Warm sunrise harbor, tiny glowing passengers walking ashore behind. Joy and release.
MIDDLE THIRD: bittersweet ending. A wide shot from high above, looking down at the glistening dark harbor platform, empty blue flooded tracks. A few nearly transparent glowing teal human silhouettes walking across the puddles on the platform trailing luminous comets. Pix in black coat, knit cap, orange headphones, seen from above in foreground center watching them, umbrella set on the ground. Pools of warm light, wet autumn paper tickets scattered. Night into lavender predawn. Strange and beautiful, intimate.
BOTTOM THIRD: devastating 'empty carriage' ending. Perfectly symmetrical one-point perspective INSIDE an eerily empty red commuter train stopped under the ocean. Long empty green seats; light through glass, shimmering schools of tiny fish outside. One abandoned pair of orange headphones with a chipped yellow paper ticket on the closest seat. No one came. Thin shaft of cold turquoise daylight rippling in from high above, deep melancholy. NO text, NO panels inside panels, only the three panoramas, exactly equal heights.
```
</details>

## Type

Barlow Condensed and Barlow Semi Condensed are bundled under the [SIL Open Font License](../../assets/fonts/OFL.txt). The upstream font trees are [Barlow Condensed](https://github.com/google/fonts/tree/main/ofl/barlowcondensed) and [Barlow Semi Condensed](https://github.com/google/fonts/tree/main/ofl/barlowsemicondensed).

## Radio

The table links to the original selected MP3s. The ElevenLabs creative flow used the English `eleven_v4` speech model and two variations per line. The first three lines used 300 credits, and the passenger and alternate ending lines used 733 credits. The total reported by the connector was 1,033 credits. Each clip has a written counterpart. [Audio](../../scripts/audio.gd) handles relative levels and music ducking, and [Line](../../scripts/nightline/line.gd) owns the captions and ending logic.

| Clip | Voice | Seconds |
| --- | --- | ---: |
| [call](../../assets/audio/voice/call.mp3) | Boopy - Grounded, Unhurried & Candid | 5.92 |
| [sister](../../assets/audio/voice/sister.mp3) | Boopy - Grounded, Unhurried & Candid | 4.64 |
| [doors](../../assets/audio/voice/doors.mp3) | Boopy - Grounded, Unhurried & Candid | 5.76 |
| [mara](../../assets/audio/voice/mara.mp3) | Ms Hyde - Warm South African Narrator | 4.96 |
| [jun](../../assets/audio/voice/jun.mp3) | Graham | 5.68 |
| [inez](../../assets/audio/voice/inez.mp3) | Elisabeth - Clear, Expressive, Explainer | 5.20 |
| [sol](../../assets/audio/voice/sol.mp3) | Connor – Authentic Kiwi Narrator | 5.28 |
| [ren](../../assets/audio/voice/ren.mp3) | Alistair Fox - Wizened Storyteller | 6.16 |
| [lio](../../assets/audio/voice/lio.mp3) | Jasmine Midnight - Tender Storyteller | 5.52 |
| [waiting](../../assets/audio/voice/waiting.mp3) | Boopy- Grounded, Unhurried and Candid | 4.48 |
| [empty](../../assets/audio/voice/empty.mp3) | Boopy- Grounded, Unhurried and Candid | 4.48 |

<details>
<summary>Performance prompts</summary>

```text
call   [hushed, urgent] Hey, it's Pix. Train Nine is calling for help. [pause] It went under the bay twelve years ago.
sister   [in disbelief] That's my sister on the train. [softly] She still thinks it's the night of the flood.
doors   [relieved] I heard the doors open. For the first time in twelve years, I heard them open.
mara   [urgent, steady] The water's at the third step. Leave your bags. I'm counting heads, not tickets.
jun   [gently, smiling] I held a hot tin against the glass. She drew a little sun in the steam.
inez   [incredulous, hushed] That sound isn't a pump. It's a second train, on the other side of the glass.
sol   [shaken] They told me the copies wouldn't dream. Then I heard my dad asking for his glasses.
ren   [uneasy, quiet] I watched him cut his own implant out. Next minute he's on the screen, waving me through.
lio   [softly, happy] Pix, I can see the sunrise from here. Will you tell Mum I got the window seat?
waiting   [quietly] Some of them made it. [pause] Can you stay with me until the next ferry?
empty   [voice breaking] Did you hear anything? [pause] Leave the radio on. Please.
```
</details>

## Foley

[render_nightline_fx.py](../../tools/render_nightline_fx.py) makes seven deterministic nonmusical recordings at 24 kHz. A spring-loaded switch clicks on button release. The glass tick confirms a placed link. The metal catch and electric discharge distinguish defensive and charged turns. The rain loop fills outdoor space. A small brass collar distinguishes a successful Listen from a transmission edit. The carriage doors hiss open and hit their rubber bumpers. The original release kept the existing music and event sounds. [Platform 4B](undercity/sources.md) adds seven illustrated sheets, five original tracks, three ambient loops and ten short effects.
