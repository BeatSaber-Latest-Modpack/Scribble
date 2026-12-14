using System;
using SiraUtil.Tools.FPFC;
using UnityEngine;

namespace Scribble
{
    internal class InputManager : MonoBehaviour
    {
        public event Action ButtonPressed;
        public event Action ButtonReleased;

        private IFPFCSettings _fpfcSettings;
        private string _triggerAxis;
        private int _mouseButton;
        private bool _wasPressed;

        public void Init(SaberType saberType, IFPFCSettings fpfcSettings)
        {
            _fpfcSettings = fpfcSettings;
            _triggerAxis = saberType == SaberType.SaberA ? "TriggerLeftHand" : "TriggerRightHand";
            _mouseButton = saberType == SaberType.SaberA ? 0 : 1;
        }

        private void Update()
        {
            var pressed = _fpfcSettings.Enabled
                ? Input.GetMouseButton(_mouseButton)
                : Input.GetAxis(_triggerAxis) > 0.8f;

            if (pressed == _wasPressed) return;
            _wasPressed = pressed;

            if (pressed) InvokeButtonPressed();
            else InvokeButtonReleased();
        }

        private void InvokeButtonPressed()
        {
            ButtonPressed?.Invoke();
        }

        private void InvokeButtonReleased()
        {
            ButtonReleased?.Invoke();
        }
    }
}
