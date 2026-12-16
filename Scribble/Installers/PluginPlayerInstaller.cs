using Zenject;

namespace Scribble.Installers
{
    internal class PluginPlayerInstaller : Installer
    {
        public override void InstallBindings()
        {
            Container.BindInterfacesTo<SongBeatCounter>().AsSingle();
            Container.BindInterfacesTo<EnvironmentLights>().AsSingle();
        }
    }
}
