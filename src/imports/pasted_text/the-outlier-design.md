Absolutely. Since you want to use **Stitch as the UI/UX design reference** and then implement the result in **Godot**, the prompt should describe the whole visual system, screens, animations, buttons, game loop, and art direction—not just the main menu.

Here is a **senior game/UI designer prompt** you can paste directly into Stitch:

Design a complete, polished, high-quality 3D game interface and visual design system for a game called **“THE OUTLIER”**.

Act as a **senior AAA game UI/UX designer and art director**. The design must be visually coherent, modern, atmospheric, highly polished, smooth, and realistic enough to be directly used as a reference for implementation in **Godot Engine**.

## 1. CORE GAME CONCEPT

The game is a 3D memory and observation game.

The player controls a small character through **3 levels**.

At the beginning of each level, the player enters an environment containing multiple objects.

The player gets exactly **30 seconds to memorize the environment**.

After the memorization phase, the gameplay begins.

The player must explore the environment and identify **the ONE object that is different from what they saw during the memorization scene**.

The game should feel like:

* Memory game
* Observation challenge
* Exploration
* Cozy but mysterious
* Cute and atmospheric
* Slightly magical
* Satisfying and relaxing
* Increasingly challenging

There are **3 levels**, with each level becoming more difficult.

---

# 2. VISUAL IDENTITY

Create a distinctive visual identity combining:

### Minecraft-inspired visual language

Use:

* Chunky/simple geometry
* Clean silhouettes
* Stylized 3D environments
* Block-inspired architecture
* Simple but beautiful materials
* Pixel-inspired details where appropriate

IMPORTANT:

Do NOT simply copy Minecraft.

Create an original visual identity inspired by the simplicity and readability of Minecraft while adding a much more polished, elegant and cinematic presentation.

### Main color palette

The entire game should revolve around three primary themes:

**SNOW / NEIGE**

* Soft white
* Cream white
* Very light gray
* Frosted surfaces
* Snow particles

**SAKURA**

* Soft pink
* Sakura blossom pink
* Slightly darker rose accents

**SPRING**

* Soft green
* Fresh grass
* Small flowers
* Warm natural colors

The combination should feel like:

**Winter transitioning into Spring + Sakura season.**

Use white, pink and green as the dominant visual language.

Avoid oversaturated neon colors.

The game should look soft, premium and harmonious.

---

# 3. GAME START / ENTRY EXPERIENCE

Design a beautiful cinematic game entrance.

When the player launches the game:

Start with a peaceful snowy/sakura environment.

Show:

* Falling snow
* Slowly moving Sakura petals
* Gentle wind
* Soft atmospheric particles
* Slight fog
* Small environmental animations
* Trees moving subtly
* Soft lighting
* Small floating particles

The camera should slowly move through the environment.

Then reveal the game's title:

**THE OUTLIER**

The title should feel mysterious but elegant.

Use subtle animation:

* Fade in
* Slight scale animation
* Sakura petals passing in front of the title
* Gentle glow
* Very subtle camera movement

Do NOT make the intro too aggressive.

The first impression should feel:

**beautiful → peaceful → mysterious → curious.**

---

# 4. MAIN MENU

Create a complete main menu.

Background:

A beautiful 3D snowy Sakura village/environment.

Include:

### Main buttons

**PLAY**

**LEVELS**

**SETTINGS**

**HOW TO PLAY**

**CREDITS**

**QUIT**

Buttons should have:

* Rounded/chunky stylized shapes
* Soft shadows
* Slight transparency where appropriate
* Sakura-inspired decorative elements
* Smooth hover animations
* Smooth click animations

When the player hovers over a button:

* Button slightly scales up
* Soft glow appears
* Small Sakura petals move around it
* UI sound feedback
* Subtle movement

When clicking:

* Quick scale-down
* Soft bounce
* Smooth transition to the next screen

---

# 5. MAIN MENU CHARACTER

Place the player's character somewhere in the main menu environment.

The character should have an idle animation.

Possible idle behaviors:

* Breathing
* Looking around
* Small head movement
* Looking at Sakura petals
* Small foot movement
* Occasional playful animation

The character should feel alive.

Avoid a completely static character.

---

# 6. LEVEL SELECT SCREEN

Create a beautiful Level Select screen.

There are exactly:

**LEVEL 1**
**LEVEL 2**
**LEVEL 3**

Represent each level with a 3D miniature environment.

### LEVEL 1

Theme:

**Snowy Sakura Village**

Difficulty:

**Easy**

Environment:

* Snow
* Sakura trees
* Small houses
* Wooden objects
* Flowers
* Lanterns
* Small paths

### LEVEL 2

Theme:

**Spring Sakura Forest**

Difficulty:

**Medium**

Environment:

* Larger forest
* More objects
* More visual details
* Flowers
* Rocks
* Trees
* Small structures
* More possible distractions

### LEVEL 3

Theme:

**Mystical Sakura Garden**

Difficulty:

**Hard**

Environment:

* Larger environment
* More objects
* More visual similarities
* Stronger distractions
* More complex object arrangements
* Magical atmosphere
* More difficult outlier

Each level card should display:

* Level number
* Level name
* Difficulty
* Best score
* Completion status
* Small environment preview

Use locked/unlocked states.

---

# 7. MEMORIZATION PHASE UI

Before gameplay starts, show a clear UI explaining:

**MEMORIZE THE ENVIRONMENT**

Then:

**You have 30 seconds.**

Create a large but elegant countdown timer.

Example:

**30**

The timer should gradually decrease.

Design the timer as a circular or stylized visual countdown.

The environment itself should remain fully visible.

Do not cover important objects with UI.

During the 30 seconds:

* Player can look around
* Player can explore the environment
* Player can memorize object positions
* Camera movement should remain smooth

Add subtle UI indicators showing that this is the **MEMORIZATION PHASE**.

Example:

**MEMORIZE**

**30 SECONDS**

At 10 seconds remaining, make the timer slightly more noticeable.

At 5 seconds:

5 → 4 → 3 → 2 → 1

Then:

**GO!**

---

# 8. GAMEPLAY UI

After memorization, transition smoothly into gameplay.

The UI should become minimal.

Display:

**FIND THE OUTLIER**

And a timer.

Example:

**TIME: 01:42**

Also display:

**OUTLIER: 0/1**

The player must find exactly one object.

Do not overcrowd the screen.

The environment should remain the main focus.

---

# 9. OUTLIER DISCOVERY

When the player approaches or interacts with the suspected object:

Show a subtle interaction indicator.

Example:

**E — INSPECT**

When the player selects the correct object:

Create a satisfying animation:

* Object highlights
* Soft Sakura particles
* Small burst of light
* Camera gently focuses on object
* UI confirmation

Display:

**OUTLIER FOUND!**

Then show:

**+100**

and a smooth transition.

If the player selects the wrong object:

Do NOT make the game frustrating.

Use:

* Small shake animation
* Soft red/pink feedback
* Short sound
* “Not this one…”

Then allow the player to continue.

---

# 10. LEVEL COMPLETION SCREEN

After finding the correct outlier, display a polished result screen.

Example:

**LEVEL COMPLETE**

Then show:

**TIME**
**MEMORY SCORE**
**ACCURACY**
**FINAL SCORE**

Use a clean card design.

Add:

**NEXT LEVEL**

**RETRY**

**LEVEL SELECT**

**MAIN MENU**

Include a small celebration:

* Sakura petals
* Snow particles
* Character celebration animation
* Soft camera movement

---

# 11. SETTINGS SCREEN

Create a detailed settings menu.

Sections:

### AUDIO

Master Volume
Music Volume
SFX Volume
UI Volume

### GRAPHICS

Quality:

* Low
* Medium
* High
* Ultra

Resolution

Fullscreen / Windowed

VSync

Shadow Quality

Particle Quality

### CONTROLS

Keyboard controls

Movement:

**W A S D**

Jump:

**SPACE**

Interact:

**E**

Pause:

**ESC**

Mouse sensitivity

Camera sensitivity

### GAMEPLAY

Show Timer

Show Interaction Indicators

Camera Shake

Motion Effects

Difficulty

### ACCESSIBILITY

UI Scale

Subtitles

Color adjustment

Reduced Motion

### OTHER

Reset Settings

Apply

Cancel

Make the settings interface clean and easy to navigate.

---

# 12. HOW TO PLAY SCREEN

Create a tutorial screen explaining the game.

Use visual illustrations.

Show:

### STEP 1

**LOOK**

Explore the environment.

### STEP 2

**MEMORIZE**

You have 30 seconds to memorize everything.

### STEP 3

**EXPLORE**

Move around the environment after the memorization phase.

### STEP 4

**FIND**

Find the object that is different.

### STEP 5

**WIN**

Find the correct outlier before time runs out.

Include small animated illustrations of the character.

---

# 13. PAUSE MENU

When pressing ESC, show:

**PAUSED**

Buttons:

**RESUME**

**RESTART LEVEL**

**SETTINGS**

**QUIT TO LEVEL SELECT**

**MAIN MENU**

The game environment should remain visible behind a subtle transparent overlay.

---

# 14. QUIT CONFIRMATION

When pressing QUIT:

Display:

**ARE YOU SURE?**

“Your current progress may be lost.”

Buttons:

**YES, QUIT**

**CANCEL**

Keep the design consistent with the rest of the game.

---

# 15. UI ANIMATION SYSTEM

The UI must feel extremely smooth.

Use:

* Ease-in/ease-out
* Soft scale transitions
* Fade transitions
* Slide transitions
* Small bounce effects
* Hover animations
* Click feedback
* Particle feedback
* Smooth screen transitions

Avoid:

* Abrupt transitions
* Excessive shaking
* Excessive glow
* Overly complicated animations
* Cheap-looking UI effects

The game should feel polished and professional.

---

# 16. ENVIRONMENT ANIMATION

The world should never feel completely static.

Include subtle animations:

* Sakura petals falling
* Snow falling
* Grass moving
* Tree branches moving
* Small flowers moving
* Clouds moving
* Ambient particles
* Lantern flickering
* Water movement
* Character idle animation
* Small environmental creatures if appropriate

Everything should remain subtle and optimized.

---

# 17. CAMERA STYLE

Use a smooth third-person camera.

The camera should feel:

* Responsive
* Smooth
* Comfortable
* Slightly cinematic

Avoid camera clipping.

Use smooth camera rotation.

Use subtle camera transitions when:

* Entering a level
* Starting memorization
* Finding the outlier
* Completing a level

---

# 18. DESIGN SYSTEM

Create a consistent design system that can be implemented in Godot.

Define:

* Button styles
* Typography
* UI hierarchy
* Colors
* Cards
* Icons
* Timers
* Progress indicators
* Menus
* Dialog boxes
* Level cards
* Notifications
* Interaction indicators

Primary visual language:

**Snow White + Sakura Pink + Spring Green**

Secondary colors should be neutral and soft.

Typography should be playful but readable.

Use a font style that feels compatible with a stylized 3D adventure game.

---

# 19. GODOT IMPLEMENTATION MINDSET

Design every screen so that it can realistically be recreated in Godot.

Prefer:

* Modular UI components
* Reusable buttons
* Reusable panels
* Reusable animations
* Consistent spacing
* Simple layered UI
* Optimized visual effects

Do not create designs that require impossible or excessively complex UI systems.

The final design should serve as a **production-ready visual reference for a Godot developer**.

---

# 20. FINAL STITCH OUTPUT

Generate the complete game UI/UX design as a coherent system.

Show:

1. Game Entry / Splash Screen
2. Main Menu
3. Level Select
4. Level 1 Preview
5. Level 2 Preview
6. Level 3 Preview
7. Memorization Phase
8. Gameplay HUD
9. Outlier Interaction
10. Correct Outlier Feedback
11. Wrong Object Feedback
12. Level Complete
13. Settings
14. How To Play
15. Pause Menu
16. Quit Confirmation

Make all screens visually connected.

The final result should look like a **professional indie/AAA-inspired 3D game interface**, combining:

**Minecraft-inspired simplicity + Sakura aesthetics + Snow + Spring + cozy atmosphere + mystery + memory gameplay.**

The most important feeling should be:

**“A beautiful peaceful world where something is subtly wrong, and I need to discover what changed.”**

Make the interface polished enough that a developer can use the Stitch design directly as the visual reference for implementing the game in Godot.
