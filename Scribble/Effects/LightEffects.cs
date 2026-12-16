using Scribble.Stores;
using UnityEngine;

namespace Scribble.Effects
{
    internal abstract class LightEffect : Effect
    {
        private const float GlowMultiplier = 3f;

        private static readonly int IdProp = Shader.PropertyToID("_Id");
        private static readonly int GlowMultiplier1 = Shader.PropertyToID("_GlowMultiplier1");
        private static readonly int GlowMultiplier2 = Shader.PropertyToID("_GlowMultiplier2");

        protected abstract int Id { get; }

        protected LightEffect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }

        public override Material CreateMaterial(CustomBrush brush)
        {
            var mat = base.CreateMaterial(brush);
            mat.SetFloat(IdProp, Id);
            // when color is coming from light
            mat.SetFloat(GlowMultiplier1, GlowMultiplier);
            // when using custom color
            mat.SetFloat(GlowMultiplier2, GlowMultiplier);
            return mat;
        }
    }

    [Effect("light.shader")]
    internal class Light1Effect : LightEffect
    {
        protected override int Id => 0;

        public Light1Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }

    [Effect("light.shader")]
    internal class Light2Effect : LightEffect
    {
        protected override int Id => 1;

        public Light2Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }

    [Effect("light.shader")]
    internal class Light3Effect : LightEffect
    {
        protected override int Id => 2;

        public Light3Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }

    [Effect("light.shader")]
    internal class Light4Effect : LightEffect
    {
        protected override int Id => 3;

        public Light4Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }

    [Effect("light.shader")]
    internal class Light5Effect : LightEffect
    {
        protected override int Id => 4;

        public Light5Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }

    [Effect("light.shader")]
    internal class Light6Effect : LightEffect
    {
        protected override int Id => 5;

        public Light6Effect(Shader shader, string name, BrushTextures brushTextures) : base(shader, name, brushTextures)
        {
        }
    }
}
