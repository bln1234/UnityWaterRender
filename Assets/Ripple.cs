using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class Ripple : MonoBehaviour
{
    public Camera mainCamera;
    public RenderTexture PrevRT;
    public RenderTexture CurrentRT;
    public RenderTexture TempRT;
    public Shader DrawShader;
    public Shader RippleShader;
    public Renderer waterRenderer;
    private Material RippleMat;
    private Material DrawMat;
    public int TextureSize = 512;
    // Start is called before the first frame update
    void Start()
    {
        mainCamera = Camera.main;
        CurrentRT = CreateRT();
        TempRT = CreateRT();
        PrevRT = CreateRT();

        DrawMat = new Material(DrawShader);
        RippleMat = new Material(RippleShader);
        GetComponent<Renderer>().material.mainTexture = CurrentRT;
    }
    public RenderTexture CreateRT()
    {
        RenderTexture rt = new RenderTexture(TextureSize, TextureSize, 0, RenderTextureFormat.RGFloat);
        rt.Create();
        return rt;
    }
    private void DrawAt(float x, float y, float radius)
    {
        DrawMat.SetTexture("_SourceTex", CurrentRT);
        DrawMat.SetVector("_Pos", new Vector4(x, y, radius)); // 绘制的位置和大小
        Graphics.Blit(null, TempRT, DrawMat); // 提交
        RenderTexture rt = TempRT;
        TempRT = CurrentRT;
        CurrentRT = rt;
    }
    // Update is called once per frame
    void Update()
    {
        if(Input.GetMouseButton(0))
        {
            Ray ray = mainCamera.ScreenPointToRay(Input.mousePosition);
            RaycastHit hit; //射线碰撞信息
            if(Physics.Raycast(ray, out hit))
            {
                Debug.Log("点击到了");
                DrawAt(hit.textureCoord.x, hit.textureCoord.y, 0.1f);
            }
        }
        RippleMat.SetTexture("_PrevRT", PrevRT);
        RippleMat.SetTexture("_CurrentRT", CurrentRT);
        Graphics.Blit(null, TempRT, RippleMat);
        Graphics.Blit(TempRT, PrevRT);
        RenderTexture rt = PrevRT;
        PrevRT = CurrentRT;
        CurrentRT = rt;
        if (waterRenderer != null) waterRenderer.material.SetTexture("_SimulationTex", CurrentRT);
    }
}
