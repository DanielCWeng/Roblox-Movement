# Animation brief

Paste this whole page as the request, with the last section filled in. It is also what a finished animation is judged by.
How poses are written: `Anim/Clip`, `Anim/Posture`. The rules of the game around them: ART.md, section 6, and FEEL.md, sections 4 and 5.

## The job

You are the key animator of a fight scene, not somebody filling in keyframes. Make a blocky Roblox body move like a drawn one in a
good anime fight: long poses one remembers, almost nothing between them, and weight that comes from the floor. Go further than
feels polite. A pose that looks too strong as a still usually looks right for the three frames in which it is seen.

The players see it from behind, at 12 studs, dozens of times a minute. So it has to read as a black shape, land exactly when the
damage does, and still be fun the five hundredth time.

## Explore before writing

1. Look at the animation as it is, in a real fight (`viewer move`) and as a strip (`viewer pose`). Write down what is weak about it.
2. Read who the character is: `docs/v3/characters/<name>.md`, "Who he is" and "Body language". Finish the sentence "Only they would
   throw it like this, because ...". If it fits two characters, look further.
3. Find who else plays it, cutscenes included, and at what speed. A pose may be frozen, held or played at a fifth of its speed there.
4. Think of three different ideas for the main pose: different in silhouette, not in degrees. Draw the three as stills, side by
   side. Take the one that can be told from the others when it is all black.

## What makes it move like anime

- **Hold, then burst** (tame and tsume). Get into the wind-up fast, stay in it while it creeps a little deeper, then cross the
  whole distance in two or three frames. The contrast is the speed; an even pace is slow at any length.
- **From the floor up.** Foot, hips, chest, shoulder, fist, each a frame or two after the one before. In the frame before contact
  the hips have arrived and the fist hasn't.
- **The contact pose is the picture.** Hitstop freezes it, so it is the strongest shape of all: one line from the back heel to the
  fist, the head going with the force.
- **Past it, then back.** One or two frames beyond the contact, then a settle that is slower than the blow.
- **Loose parts arrive late.** When the body is thrown back, the arms stay in front for a moment. The head whips after the chest.
- **A hit starts broken.** The first frame is already the damaged pose; nobody eases into being punched. Quick in, slow out, and
  the balance comes back last.
- **Each blow asks for the next.** It ends wound up for the one that follows.

## Habits to break

These are what comes out when nobody decides. Look for each one by name:

- Every joint has its key on the same frame, so the whole body starts and stops together.
- Wind-up, blow, guard: three poses with the same easings and nearly the same spacing in every move.
- Both arms do the same thing, mirrored. Hips and chest turn but never tilt.
- The head looks calmly ahead whatever happens to the body.
- The back foot doesn't move; the punch is an arm on a statue.
- It is back in a tidy guard long before the stun or the recovery is over.
- The "stronger" version is the same pose with bigger numbers.
- A wobble or a sine wave on top where a pose is missing.

When the first version is done, look for which habit it fell into instead, and add that to the list.

## What stays

Names, lengths and `Contact` frames. The striking hand and its reach at contact. Start of one punch = end of the one before. Feet on
the floor unless they are meant to leave it. Nothing that hides the opponent's wind-up.

## For a cutscene (only when one is asked for)

One idea per shot, and the camera serves it. Quiet before loud: hold a still picture longer than is comfortable, then let everything
happen at once. Change the size of things between shots, a tiny figure and then an eye. One impact frame at the peak, not five. End
on a pose, not on an effect.

## Looking at it

Draw old and new from the same camera, at full speed and at half. Then ask: can one tell the frames apart in black? Which part moves
first? Does it fit this character and nobody else? Is there a frame one would put on a poster? Fix the weakest answer and draw it
again, at least twice. Whether it *feels* right is for a person with the game in their hands.

## This time

- **Animations:** ...
- **Whose, and who they are in one line:** ...
- **Don't touch:** ...
- **Stop and show when:** ...

## Where this comes from

- [Tame and tsume](https://toonkit.io/en/glossary/tame-tsume); [Street Fighter punches from the hips](https://80.lv/articles/street-fighter-making-fight-moves-that-feel-right); [a stepped Guilty Gear combo](https://80.lv/articles/animating-guilty-gear-inspired-fighting-game-combo-in-maya/).
- [Hits start from the damaged pose](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects); [Sakurai on hitstop](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/).
