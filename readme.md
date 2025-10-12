# DST Farmer Robot

## Introduction
This is a mod for **Don't Starve Together**, which adds a new tool robot to help you with farming.

It currently supports:

- Finding seeds on the ground and in containers and plant them in the farm soils.
- Tending to plants that are currently suffering from "happiness" stress.
- Finding a nearby pond as water source and water plants that need water.

Note: No recipe has been added to the robot, so you can only craft it by calling `c_spawn("farmer_storage_robot")` in the console to spawn one for now.

## How to Install
I haven't uploaded it onto Steam Workshop, so currently the only way to install is to download the scripts and put them in the mod folder.

1. Open the game folder by clicking Settings Icon -> Management -> Explore Local Files.
2. Enter `mods` folder.
3. Create a new folder under the `mods` folder, for example, `farmer-robot`.
4. Copy all the files in the repository into `farmer-robot` folder, with `modinfo.lua` and `modmain.lua` under the `farmer-robot` folder.
5. Launch your game, you should find it in server's mods.

## Future Plans
I plan to add some new features into the mod, such as:

- Support setting the ratio of plants on the same farm, so that plants can grow without fertilization stresss.
- Support finding fertilizers in containers and fertilize plants in need.
- Add a recipe to craft the robot.
- Add fuels.

If you have any suggestions or recommendations, feel free to open an issue, or contact me via email.

## Testings
The mod hasn't undergone efficient test, including multi-player scenarios.

You'd better have your game saves backuped before loading the mod.

## Known Bugs
- The robot will try to get seeds or fertilizers in Wilson's Beard.

## For Contributors
I'm currently implementing the robot by referencing the official "storage_robot".

Feel free to open a pull request!
