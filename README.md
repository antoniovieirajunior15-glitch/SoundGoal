
<p align="center">
  <img src="SoundGoal%20iOS/Assets.xcassets/logo.imageset/Pixel%20Sound%20Goal%20Badge.png" alt="SoundGoal" width="220">
</p>
 
<h1 align="center">SoundGoal ⚽🔊</h1>
 
<p align="center">
  <b>Score goals without seeing the ball.</b><br>
  A blind football game for iOS that you play with your hearing and your sense of touch.
</p>
 
---
 
## 📖 About
 
In **blind football** (5-a-side football for visually impaired players), the ball has bells inside it. Outfield players wear blindfolds so everyone plays on equal terms, and teammates guide the player with the ball by calling out which way to shoot.
 
**SoundGoal** puts you in that position. The screen goes dark, and you have to find the ball by touch, listen to your coach, and shoot in the right direction. Each round has 5 shots, and at the end the game shows how many goals you scored.
 
## 🌟 Features
 
- **Illustrated Tutorial:** A pixel art introduction explains the rules of blind football, with typewriter-style captions and illustrations for each step.
- **Play in the Dark:** The screen goes black during each play, and the ball appears in a random spot on the field. You find it by moving your finger until a vibration tells you that you've reached it.
- **Coach Voice Guidance:** After you find the ball, the coach calls out the direction (*"LEFT! LEFT!"*, *"RIGHT! RIGHT!"* or *"MIDDLE!"*) and then tells you when to shoot (*"NOW! SHOOT!"* or *"GO! GO! GO!"*).
- **Spatial Audio Mode:** In **headphone mode**, the coach's call plays **only in your left or only in your right ear**, matching the side to shoot at, using **AVAudioEngine** panning. Without headphones, the coach speaks through the speaker.
- **Haptic Feedback:** Distinct vibration patterns for finding the ball, kicking, scoring (three strong pulses) and hitting the post, built with **UIImpactFeedbackGenerator**.
- **Swipe to Shoot:** Hold the ball and swipe up in the direction the coach called. The ball spins as you drag it and follows the angle of your swipe.
- **Four Shot Outcomes:** Every shot ends as a **goal**, **save**, **post** or **miss**, each with its own animation and sound, including the crowd cheering on a goal.
- **Reactive Net and Goalkeeper:** The net ripples where the ball hits, using **SKWarpGeometryGrid**, and the goalkeeper dives with a frame-by-frame animation, always to the side opposite the coach's call.
- **Customizable Options:** A dedicated **Options** screen lets you turn sound and vibration on or off.
 
## 🎮 How to Play
 
1. **Search:** Move your finger across the lower part of the field until you feel a vibration. That means you found the ball.
2. **Listen:** Keep your finger on the ball and listen to the coach call the direction.
3. **Shoot:** When the coach says to shoot, swipe up toward the called side and let go.
 
> 💡 **Tip:** The goalkeeper always dives to the side **opposite** the coach's call. Trust what you hear!
 
## ⚙️ Technologies Used
 
The project is built entirely with native Apple frameworks, using sound and touch as the main ways to play.
 
- **Platform:** iOS / iPadOS (Deployment Target: 26.5+)
- **Language:** Swift 5.0+
- **Game Engine:** SpriteKit
- **Audio:** AVFoundation (AVAudioPlayer and AVAudioEngine with stereo panning)
- **Haptics:** UIKit (UIImpactFeedbackGenerator)
- **Visual Effects:** SKWarpGeometryGrid for the net animation
- **Art Style:** Pixel art with the *Retro Gaming* font

## 🚀 Getting Started
 
**Requirements:**
 
- **Xcode:** 26 or later
- **Device:** iPhone or iPad running iOS/iPadOS 26.5 or later
 
**Steps:**
 
1. Clone the repository and open the project:
   ```bash
   git clone https://github.com/antoniovieirajunior15-glitch/SoundGoal.git
   cd SoundGoal
   open SoundGoal.xcodeproj
   ```
2. Open `SoundGoal.xcodeproj` in Xcode.
3. Select the **SoundGoal iOS** target and choose your team under *Signing & Capabilities*.
4. Build and run (`⌘R`).
 
> 📱 **Note:** Use a **physical device** if you can. The simulator doesn't vibrate, and headphone mode works best with real headphones.
