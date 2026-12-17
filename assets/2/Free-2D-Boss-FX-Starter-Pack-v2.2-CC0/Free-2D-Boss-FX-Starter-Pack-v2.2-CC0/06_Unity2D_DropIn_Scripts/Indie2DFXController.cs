using System.Collections;
using UnityEngine;

/// <summary>
/// Drop onto any Unity 2D SpriteRenderer using Sprites/Indie2D/PixelOutlineHitFlash
/// for instant 1-line Hit Flash, Squash & Stretch, and Micro Recoil!
/// </summary>
[RequireComponent(typeof(SpriteRenderer))]
public class Indie2DFXController : MonoBehaviour
{
    private SpriteRenderer _sr;
    private Material _mat;
    private Vector3 _baseScale;

    void Awake()
    {
        _sr = GetComponent<SpriteRenderer>();
        _mat = _sr.material;
        _baseScale = transform.localScale;
    }

    public void HitFlash(float duration = 0.12f, Color? color = null)
    {
        StopCoroutine(nameof(HitFlashRoutine));
        StartCoroutine(HitFlashRoutine(duration, color ?? Color.white));
    }

    private IEnumerator HitFlashRoutine(float dur, Color c)
    {
        if (_mat.HasProperty("_FlashColor")) _mat.SetColor("_FlashColor", c);
        float t = 0f;
        while (t < dur)
        {
            if (_mat.HasProperty("_HitFlash")) _mat.SetFloat("_HitFlash", 1f - (t / dur));
            t += Time.deltaTime;
            yield return null;
        }
        if (_mat.HasProperty("_HitFlash")) _mat.SetFloat("_HitFlash", 0f);
    }

    public void SquashStretch(float sx = 1.28f, float sy = 0.74f, float duration = 0.16f)
    {
        StopCoroutine(nameof(SquashRoutine));
        StartCoroutine(SquashRoutine(sx, sy, duration));
    }

    private IEnumerator SquashRoutine(float sx, float sy, float dur)
    {
        Vector3 start = new Vector3(_baseScale.x * sx, _baseScale.y * sy, _baseScale.z);
        float t = 0f;
        while (t < dur)
        {
            transform.localScale = Vector3.Lerp(start, _baseScale, t / dur);
            t += Time.deltaTime;
            yield return null;
        }
        transform.localScale = _baseScale;
    }
}
