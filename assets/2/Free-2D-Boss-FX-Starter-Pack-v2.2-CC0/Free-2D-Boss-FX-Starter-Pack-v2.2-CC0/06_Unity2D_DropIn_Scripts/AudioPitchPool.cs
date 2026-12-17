using UnityEngine;

/// <summary>
/// Plays our 3 pitch-varied 16-bit .WAV SFX clips with zero repetitive ear fatigue!
/// </summary>
[RequireComponent(typeof(AudioSource))]
public class AudioPitchPool : MonoBehaviour
{
    public AudioClip[] variants;
    [Range(0f, 0.2f)] public float pitchJitter = 0.06f;
    private AudioSource _src;
    private int _last = -1;

    void Awake() => _src = GetComponent<AudioSource>();

    public void PlayVaried()
    {
        if (variants == null || variants.Length == 0) return;
        int idx = Random.Range(0, variants.Length);
        if (variants.Length > 1 && idx == _last) idx = (idx + 1) % variants.Length;
        _last = idx;
        _src.pitch = Random.Range(1f - pitchJitter, 1f + pitchJitter);
        _src.PlayOneShot(variants[idx]);
    }
}
