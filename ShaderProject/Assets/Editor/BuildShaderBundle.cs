using System;
using System.IO;
using UnityEditor;
using UnityEngine;

public static class BuildShaderBundle
{
    private const string BundleName = "scribbleassets";

    private static readonly string[] Shaders =
    {
        "Assets/shaders/simple.shader",
        "Assets/shaders/animated.shader",
        "Assets/shaders/dotbpm.shader",
        "Assets/shaders/light.shader",
        "Assets/shaders/customsimplelittube.shader",
        "Assets/shaders/UIShader.shader",
        "Assets/shaders/sh_brush.shader",
    };

    public static void Run()
    {
        var args = Environment.GetCommandLineArgs();
        var output = args[Array.IndexOf(args, "-out") + 1];

        XRSetup.EnsureSinglePassInstanced();

        foreach (var path in Shaders)
        {
            AssetDatabase.ImportAsset(path, ImportAssetOptions.ForceUpdate);
            var shader = AssetDatabase.LoadAssetAtPath<Shader>(path);
            if (shader == null) throw new Exception($"{path} not found");
            if (!ShaderUtil.ShaderHasError(shader)) continue;
            foreach (var message in ShaderUtil.GetShaderMessages(shader))
                Debug.LogError($"{path}:{message.line} {message.message}");
            throw new Exception($"{path} has compile errors");
        }

        var assets = new string[Shaders.Length + 2];
        Shaders.CopyTo(assets, 0);
        assets[assets.Length - 2] = "Assets/shaders/mat_brush.mat";
        assets[assets.Length - 1] = "Assets/brush_tex.png";

        Directory.CreateDirectory(output);
        var builds = new[] { new AssetBundleBuild { assetBundleName = BundleName, assetNames = assets } };
        var manifest = BuildPipeline.BuildAssetBundles(output, builds, BuildAssetBundleOptions.ChunkBasedCompression, BuildTarget.StandaloneWindows64);
        if (manifest == null) throw new Exception("Asset bundle build failed");
    }
}
