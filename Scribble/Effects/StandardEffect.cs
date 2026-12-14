using Scribble.Stores;
using UnityEngine;

namespace Scribble.Effects
{
    [Effect("simple.shader")]
    internal class StandardEffect : Effect
    {
        public StandardEffect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }
}
