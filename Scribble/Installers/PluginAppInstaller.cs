using System;
using System.Linq;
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

            // Runs again when the game restarts its menu, so this has to be reset too
            _config.FirstTimeLaunch = _config.LastUsedVersion == "0.0.0";
            _config.LastUsedVersion = metadata.HVersion.ToString();
        }

        public override void InstallBindings()
        {
            Container.BindInstance(_config);
            Container.Bind<PluginDirectories>().AsSingle();

            var launchOptions = new LaunchOptions();

            if (Environment.GetCommandLineArgs().Any(x => x.ToLower() == "fpfc"))
            {
                launchOptions.FPFC = true;
            }

            Container.BindInstance(launchOptions);

            Container.BindInterfacesAndSelfTo<AssetLoader>().AsSingle();
            Container.Bind<EffectStore>().AsSingle();
            Container.Bind<BrushTextures>().AsSingle();
            Container.BindInterfacesAndSelfTo<BrushStore>().AsSingle();
            Container.BindInterfacesAndSelfTo<ScribbleContainer>().FromNewComponentOnNewGameObject().AsSingle();
            Container.Bind<SaveSystem>().AsSingle();
            Container.Bind<PrimitiveMeshLoader>().AsSingle();
            Container.Bind<BrushMeshDrawer>().AsTransient();

            Container.Bind<Initializer>().AsSingle();
        }
    }
}