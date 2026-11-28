#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace MagicLibrary.EditorTools
{
    public static class AndroidBuild
    {
        [MenuItem("MagicLibrary/Build Android APK")]
        public static void Build()
        {
            ProjectBootstrap.EnsureProject();
            if (EditorUserBuildSettings.activeBuildTarget != BuildTarget.Android)
                throw new InvalidOperationException("Unity Editor must start with -buildTarget Android.");
            PlayerSettings.SetScriptingBackend(NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            EditorUserBuildSettings.buildAppBundle = false;
            var destination = Path.Combine(Directory.GetParent(Application.dataPath).FullName, "Builds/Android/MagicLibrary.apk");
            Directory.CreateDirectory(Path.GetDirectoryName(destination));
            var options = new BuildPlayerOptions
            {
                scenes = new[] { "Assets/_Project/Scenes/Bootstrap.unity" },
                locationPathName = destination,
                target = BuildTarget.Android,
                options = BuildOptions.None
            };
            var report = BuildPipeline.BuildPlayer(options);
            if (report == null || report.summary.result != BuildResult.Succeeded)
                throw new Exception("Android build failed; review editor build log.");
            Debug.Log("[MagicLibrary] Android APK: " + destination);
        }
    }
}
#endif
