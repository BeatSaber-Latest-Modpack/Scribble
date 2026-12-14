using IPA;
using IPA.Config.Stores;
using IPA.Loader;
using Scribble.Installers;
using SiraUtil.Zenject;
using Config = IPA.Config.Config;

namespace Scribble
{
    [Plugin(RuntimeOptions.DynamicInit)]
    internal class Plugin
    {
        IPA.Logging.Logger Logger { get; set; }

        [Init]
        public Plugin(IPA.Logging.Logger logger, Config config, Zenjector zenjector, PluginMetadata metadata)
        {
            Logger = logger;
            zenjector.Install<PluginAppInstaller>(Location.App, config.Generated<PluginConfig>(), metadata);
            zenjector.Install<PluginMenuInstaller>(Location.Menu);
            zenjector.Install<PluginPlayerInstaller>(Location.Player);
            zenjector.UseLogger(Logger);
        }

        [OnEnable]
        public void OnEnable()
        {

        }

        [OnDisable]
        public void OnDisable()
        {

        }
    }
}
