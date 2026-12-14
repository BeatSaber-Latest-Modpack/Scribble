using IPA.Loader;
using Scribble.Stores;
using Zenject;

namespace Scribble.Installers
{
    internal class PluginAppInstaller : Installer
    {
        private readonly PluginConfig _config;

        public PluginAppInstaller(PluginConfig config, PluginMetadata metadata)
        {
            _config = config;

            _config.FirstTimeLaunch = _config.LastUsedVersion == "0.0.0";
            _config.LastUsedVersion = metadata.HVersion.ToString();
        }

        public override void InstallBindings()
        {
            Container.BindInstance(_config);
            Container.Bind<PluginDirectories>().AsSingle();

            Container.BindInterfacesAndSelfTo<AssetLoader>().AsSingle();
            Container.Bind<EffectStore>().AsSingle();
            Container.Bind<BrushTextures>().AsSingle();
            Container.BindInterfacesAndSelfTo<BrushStore>().AsSingle();
            Container.BindInterfacesAndSelfTo<ScribbleContainer>().FromNewComponentOnNewGameObject().AsSingle();
            Container.BindInterfacesAndSelfTo<BeatClock>().AsSingle();
            Container.Bind<SaveSystem>().AsSingle();
            Container.Bind<PrimitiveMeshLoader>().AsSingle();
            Container.Bind<BrushMeshDrawer>().AsTransient();

            Container.Bind<Initializer>().AsSingle();
        }
    }
}