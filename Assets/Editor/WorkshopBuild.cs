using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class WorkshopBuild
{
    const string Scene = "Assets/Workshop.unity";

    [MenuItem("Workshop/Create scene")]
    public static void Create()
    {
        if (!Application.isBatchMode && !EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene);
        new GameObject("Workshop").AddComponent<Workshop>();
        if (!EditorSceneManager.SaveScene(scene, Scene)) throw new System.Exception("Scene save failed");
        EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(Scene, true) };
    }

    [MenuItem("Workshop/Build APK")]
    public static void Build()
    {
        if (EditorUserBuildSettings.activeBuildTarget != BuildTarget.Android)
            throw new System.Exception("Switch to Android first");
        if (!System.IO.File.Exists(Scene)) Create();
        if (!System.IO.File.Exists(Scene)) return;
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.piplai.workshop");
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARMv7 | AndroidArchitecture.ARM64;
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        EditorUserBuildSettings.buildAppBundle = false;
        EditorUserBuildSettings.exportAsGoogleAndroidProject = false;
        System.IO.Directory.CreateDirectory("Build");
        var report = BuildPipeline.BuildPlayer(new[] { Scene }, "Build/Workshop.apk", BuildTarget.Android, BuildOptions.None);
        if (report.summary.result != BuildResult.Succeeded) throw new System.Exception("APK build failed");
    }
}
