using System;
using System.Linq;
using UnityEngine;
using Zenject;
using Object = UnityEngine.Object;

namespace Scribble
{
    internal class EnvironmentLights : ITickable, IDisposable
    {
        private static readonly int LightCountProp = Shader.PropertyToID("_ScribbleLightCount");

        private const int MenuLightCount = 1;

        private bool _counted;

        public void Tick()
        {
            if (_counted) return;
            _counted = true;
            Shader.SetGlobalFloat(LightCountProp, CountLights());
        }

        public void Dispose()
        {
            SetMenuLightCount();
        }

        public static void SetMenuLightCount()
        {
            Shader.SetGlobalFloat(LightCountProp, MenuLightCount);
        }

        private static int CountLights()
        {
            var single = Object.FindObjectsByType<LightmapLightWithIds>(FindObjectsSortMode.None).Select(x => (int)x.bakeId);
            var multiple = Object.FindObjectsByType<LightmapLightsWithIds>(FindObjectsSortMode.None)
                .SelectMany(x => x._lightIntensityData).Select(x => (int)x.bakeId);
            return single.Concat(multiple).DefaultIfEmpty(0).Max();
        }
    }
}
