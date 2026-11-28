#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace MagicLibrary.EditorTools
{
    public static class ProjectBootstrap
    {
        private const string ScenePath = "Assets/_Project/Scenes/Bootstrap.unity";
        private const string PrefabPath = "Assets/_Project/Prefabs/Cards/SpellbookCard.prefab";

        [MenuItem("MagicLibrary/Initialize Project")]
        public static void EnsureProject()
        {
            EnsureDirectory("Assets/_Project/Scenes");
            EnsureDirectory("Assets/_Project/Prefabs/Cards");
            AssetDatabase.Refresh();

            if (AssetDatabase.LoadAssetAtPath<GameObject>(PrefabPath) == null)
                CreateCardPrefab();
            if (!File.Exists(ScenePath))
                CreateInitialScene();

            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(ScenePath, true) };
            PlayerSettings.companyName = "MagicLibrary";
            PlayerSettings.productName = "MagicLibrary";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
            PlayerSettings.SetApplicationIdentifier(UnityEditor.Build.NamedBuildTarget.Android, "com.goren98.magiclibrary");
            EditorSettings.serializationMode = SerializationMode.ForceText;
            EditorSettings.externalVersionControl = "Visible Meta Files";
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("[MagicLibrary] Bootstrap complete; scene and prefab are idempotent.");
        }

        private static void EnsureDirectory(string path)
        {
            Directory.CreateDirectory(Path.Combine(Directory.GetParent(Application.dataPath).FullName, path));
        }

        private static void CreateInitialScene()
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var camera = new GameObject("Main Camera", typeof(Camera), typeof(AudioListener));
            camera.tag = "MainCamera";
            var cam = camera.GetComponent<Camera>();
            cam.orthographic = true;
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = new Color(0.07f, 0.08f, 0.14f);

            var canvasObject = new GameObject("Main Canvas", typeof(RectTransform),
                typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1080, 2400);
            scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            scaler.matchWidthOrHeight = 0.5f;
            canvasObject.AddComponent<MagicLibrary.Presentation.SafeAreaFitter>();

            var root = new GameObject("Library Screen", typeof(RectTransform), typeof(Image));
            root.transform.SetParent(canvasObject.transform, false);
            var rect = (RectTransform)root.transform;
            rect.anchorMin = Vector2.zero;
            rect.anchorMax = Vector2.one;
            rect.offsetMin = rect.offsetMax = Vector2.zero;
            root.GetComponent<Image>().color = new Color(0.10f, 0.12f, 0.18f);
            CreateLabel(root.transform, "Magic Library", new Vector2(0, 500), 65);
            CreateLabel(root.transform, "Project bootstrap placeholder - P1 gameplay pending",
                new Vector2(0, 330), 31);
            var button = new GameObject("Open Inventory (placeholder)", typeof(RectTransform),
                typeof(Image), typeof(Button));
            button.transform.SetParent(root.transform, false);
            var buttonRect = (RectTransform)button.transform;
            buttonRect.sizeDelta = new Vector2(680, 150);
            buttonRect.anchoredPosition = new Vector2(0, 0);
            button.GetComponent<Image>().color = new Color(0.30f, 0.39f, 0.61f);
            CreateLabel(button.transform, "Inventory - Coming Soon", Vector2.zero, 32);

            var eventSystem = new GameObject("EventSystem", typeof(EventSystem), typeof(StandaloneInputModule));
            EditorSceneManager.SaveScene(scene, ScenePath);
            Debug.Log("[MagicLibrary] Created " + ScenePath);
        }

        private static void CreateLabel(Transform parent, string value, Vector2 position, int size)
        {
            var label = new GameObject("Label", typeof(RectTransform), typeof(Text));
            label.transform.SetParent(parent, false);
            var r = (RectTransform)label.transform;
            r.sizeDelta = new Vector2(960, 180);
            r.anchoredPosition = position;
            var text = label.GetComponent<Text>();
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.text = value;
            text.fontSize = size;
            text.color = Color.white;
            text.alignment = TextAnchor.MiddleCenter;
            text.resizeTextForBestFit = true;
        }

        private static void CreateCardPrefab()
        {
            var card = new GameObject("SpellbookCard", typeof(RectTransform), typeof(Image),
                typeof(MagicLibrary.Presentation.SpellbookCardView));
            var rect = (RectTransform)card.transform;
            rect.sizeDelta = new Vector2(320, 460);
            card.GetComponent<Image>().color = new Color(0.25f, 0.32f, 0.48f);
            CreateLabel(card.transform, "Spellbook", Vector2.zero, 36);
            PrefabUtility.SaveAsPrefabAsset(card, PrefabPath);
            UnityEngine.Object.DestroyImmediate(card);
            Debug.Log("[MagicLibrary] Created " + PrefabPath);
        }
    }
}
#endif
