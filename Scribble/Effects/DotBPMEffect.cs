using Scribble.Stores;
using UnityEngine;

namespace Scribble.Effects
{
    [Effect("dotbpm.shader")]
    internal class DotBPMEffect : Effect
    {
        public DotBPMEffect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }

        public override Material CreateMaterial(CustomBrush brush)
        {
            var mat = base.CreateMaterial(brush);
            mat.SetColor("_Color2", brush.Color);
            return mat;
        }
    }
}
