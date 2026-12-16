using System;
using UnityEngine;
using Zenject;

namespace Scribble
{
    internal class BeatClock : ITickable
    {
        private static readonly int BeatProp = Shader.PropertyToID("_ScribbleBeat");

        public bool SongPlaying { get; set; }

        public void SetBeat(float beat)
        {
            Shader.SetGlobalFloat(BeatProp, beat);
        }

        public void Tick()
        {
            if (!SongPlaying) SetBeat(Time.time);
        }
    }

    internal class SongBeatCounter : ILateTickable, IDisposable
    {
        private readonly BeatClock _clock;
        private readonly IAudioTimeSource _audioTimeSource;
        private readonly IBpmController _bpmController;

        private float _beat;
        private float _lastSongTime;

        public SongBeatCounter(BeatClock clock, IAudioTimeSource audioTimeSource, IBpmController bpmController)
        {
            _clock = clock;
            _audioTimeSource = audioTimeSource;
            _bpmController = bpmController;
        }

        public void LateTick()
        {
            var songTime = _audioTimeSource.songTime;
            _beat += (songTime - _lastSongTime) * _bpmController.currentBpm / 60f;
            _lastSongTime = songTime;
            _clock.SongPlaying = true;
            _clock.SetBeat(_beat);
        }

        public void Dispose()
        {
            _clock.SongPlaying = false;
        }
    }
}
