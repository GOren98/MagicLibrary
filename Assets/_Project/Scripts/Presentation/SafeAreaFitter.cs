using UnityEngine;

namespace MagicLibrary.Presentation
{
    [RequireComponent(typeof(RectTransform))]
    public sealed class SafeAreaFitter : MonoBehaviour
    {
        private RectTransform rect;
        private Rect lastSafeArea;
        private Vector2Int lastScreen;

        private void Awake() { rect = GetComponent<RectTransform>(); Apply(); }
        private void Update()
        {
            if (lastSafeArea != Screen.safeArea || lastScreen != new Vector2Int(Screen.width, Screen.height))
                Apply();
        }
        private void Apply()
        {
            if (rect == null || Screen.width <= 0 || Screen.height <= 0) return;
            var area = Screen.safeArea;
            rect.anchorMin = new Vector2(area.xMin / Screen.width, area.yMin / Screen.height);
            rect.anchorMax = new Vector2(area.xMax / Screen.width, area.yMax / Screen.height);
            rect.offsetMin = rect.offsetMax = Vector2.zero;
            lastSafeArea = area;
            lastScreen = new Vector2Int(Screen.width, Screen.height);
        }
    }
}
