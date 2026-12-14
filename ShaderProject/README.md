# Scribble shaders

The shaders and the brush indicator material of the mod, for Beat Saber 1.47+ (Unity 6, URP).
They replace the Unity 2019 ones, most of which are magenta or invisible in URP.

| File | Used for |
| --- | --- |
| `simple.shader`, `animated.shader`, `dotbpm.shader`, `light.shader`, `customsimplelittube.shader` | Effects (`Scribble/Effects`) |
| `UIShader.shader` | Buttons of the drawing panel |
| `sh_brush.shader`, `mat_brush.mat`, `brush_tex.png` | Brush indicator at the saber tips |

Beat Saber turns framebuffer alpha into bloom, so the alpha a shader returns is its glow.

The compiled bundle is embedded in the mod as `Scribble/Resources/scribbleassets`.

To rebuild it (must use the game's Unity version, currently 6000.3.19f1), run:

    Unity.exe -batchmode -nographics -quit -projectPath <this folder> -executeMethod BuildShaderBundle.Run -out <dir>

then copy `<dir>/scribbleassets` over `Scribble/Resources/scribbleassets`.
