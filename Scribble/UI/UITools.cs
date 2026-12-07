using HMUI;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;

namespace Scribble
{
    internal static class UITools
    {
        public static Image CreateImage(this RectTransform parent, Vector2 anchoredPosition, Vector2 sizeDelta)
        {
            var image_go = new GameObject("Image");
            var imageComp = image_go.AddComponent<Image>();
            imageComp.rectTransform.SetParent(parent, false);
            imageComp.rectTransform.anchorMin = new Vector2(0.5f, 0.5f);
            imageComp.rectTransform.anchorMax = new Vector2(0.5f, 0.5f);
            imageComp.rectTransform.sizeDelta = sizeDelta;
            imageComp.rectTransform.anchoredPosition = anchoredPosition;

            return imageComp;
        }

        public static GameObject CreateFromInstance<T>(this Transform parent, string name, bool worldPositionStays = false) where T : Component
        {
            GameObject go = Object.FindObjectsOfType<T>(true).First(g => g.name == name).gameObject;
            return Object.Instantiate(go, parent, worldPositionStays);
        }

        public static ScribbleUISimpleButton CreateSimpleButton(this Transform parent, string text, ButtonColors? buttonColors = null)
        {
            GameObject go = parent.CreateFromInstance<NoTransitionsButton>("ApplyButton");
            return new ScribbleUISimpleButton(go, text, buttonColors);
        }

        public static GameObject GetChild(this GameObject go, string path)
        {
            return go.transform.Find(path).gameObject;
        }

        public static T GetComponent<T>(this GameObject go, string path) where T : Component
        {
            return go.GetChild(path).GetComponent<T>();
        }
    }
}