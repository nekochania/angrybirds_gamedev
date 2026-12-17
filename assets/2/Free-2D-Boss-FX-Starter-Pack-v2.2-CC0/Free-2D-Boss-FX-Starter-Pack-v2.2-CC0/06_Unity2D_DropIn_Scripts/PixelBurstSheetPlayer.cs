using UnityEngine;

/// <summary>
/// Plays any sliced horizontal PixelBurst / ShatterKnit sprite sheet on a SpriteRenderer.
/// </summary>
[RequireComponent(typeof(SpriteRenderer))]
public class PixelBurstSheetPlayer : MonoBehaviour
{
    public Sprite[] frames;
    public float fps = 14f;
    public bool loop = false;
    public bool destroyOnFinish = true;

    private SpriteRenderer _sr;
    private float _timer;
    private int _idx;

    void Awake() => _sr = GetComponent<SpriteRenderer>();

    void Update()
    {
        if (frames == null || frames.Length == 0) return;
        _timer += Time.deltaTime * fps;
        _idx = Mathf.FloorToInt(_timer);
        if (_idx >= frames.Length)
        {
            if (loop) { _timer %= frames.Length; _idx = 0; }
            else { if (destroyOnFinish) Destroy(gameObject); else enabled = false; return; }
        }
        _sr.sprite = frames[_idx];
    }
}
