About
In blind football (5-a-side football for visually impaired players), the ball has bells inside it. Outfield players wear blindfolds so everyone plays on equal terms, and teammates guide the player with the ball by calling out which way to shoot.
SoundGoal puts you in that position. The screen goes dark, and you have to:
Find the ball using only touch and vibration.

Listen to your coach, who calls out where to shoot: left, right or straight ahead.
Shoot by swiping up in that direction, and try to get the ball past the goalkeeper.
Each round has 5 shots. At the end, the game shows how many goals you scored.
Features

Illustrated tutorial in pixel art that explains the rules of blind football, with typewriter-style captions.
Play in the dark: the screen goes black during each play, and the ball appears in a random spot.

Two game modes:
Without headphones: the coach speaks through the speaker.
With headphones: the call plays only in your left or only in your right ear, matching the side to shoot at (positioned with AVAudioEngine).

Haptic feedback with different patterns for finding the ball, kicking, scoring (three strong pulses) and hitting the post.

Four shot outcomes: goal, save, post and miss, each with its own animation and sound.

Net that ripples where the ball hits (built with SKWarpGeometryGrid) and a frame-by-frame animated goalkeeper.

options screen to turn sound and vibration on or off.


How to play
Step	What to do
1. Search	Move your finger across the lower part of the field until a vibration tells you that you found the ball.
2. Listen	Keep your finger on the ball and listen to the coach: "LEFT! LEFT!", "RIGHT! RIGHT!" or "MIDDLE!".
3. Shoot	When you hear "NOW! SHOOT!" or "GO! GO! GO!", swipe up in that direction and let go.
The goalkeeper always dives to the side opposite to the coach's call. Trust what you hear!


Built with
Swift + SpriteKit for scenes, animations and shot physics

AVFoundation (AVAudioPlayer and AVAudioEngine with pan) for music, sound effects and left/right coach calls

UIKit (UIImpactFeedbackGenerator) for haptic feedback

Pixel art graphics and the Retro Gaming font

Getting started
Requirements: a Mac with Xcode 26 or later, and an iPhone or iPad running iOS/iPadOS 26.5 or later.

bash
git clone https://github.com/<your-username>/SoundGoal.git
cd SoundGoal
open SoundGoal.xcodeproj

In Xcode, select the SoundGoal iOS target, choose your team under Signing & Capabilities, and run (⌘R).
📱 Use a physical device if you can. The simulator doesn't vibrate, and headphone mode works best with real headphones.

