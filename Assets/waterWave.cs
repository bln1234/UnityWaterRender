using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class waterWave : PostEffectBase
{
    public Shader m_Shader;
    private Material m_Material;
    private Vector4[] wavPoses = new Vector4[10];
    public Material material
    {
        get
        {
            m_Material = CheckShaderAndCreateMaterial(m_Shader, m_Material);
            return m_Material;
        }
    }
    /// <summary>
    /// 水波的振幅
    /// </summary>
    [SerializeField]
    private float WaveStrength = 0.03f;

    /// <summary>
    /// 水波往外的速度
    /// </summary>
    [SerializeField]
    private float WaveSpeed = 15;

    /// <summary>
    /// 水波的波长（越大波长越短）
    /// </summary>
    [SerializeField]
    private float WaveLength = 70;
    /// <summary>
    /// 水波从里到外波长减弱的因子
    /// </summary>
    [SerializeField]
    private float _WaveStrengthFallFactor = 0.2f;

    /// <summary>
    /// 截取水波的半径增大的速度
    /// </summary>
    [SerializeField]
    private float WaveDistanceFactor = 0.6f;

    /// <summary>
    /// 截取水波的宽度
    /// </summary>
    [SerializeField]
    private float WaveWidth = 0.1f;
    //水波往外扩散的距离，在此范围内的uv坐标才会收到影响
    //for循环下每个点都是独立的，需要记录其自己的开始时间，传播距离和距离变化因子
    private float[] curWaveDistance = new float[10];
    private float[] waveStartTime = new float[10];
    private float[] curWaveDistanceFactor = new float[10];
    private Vector4 wavePos = new Vector4(0.5f, 0.5f, 0, 0);
    //用于指定当前赋值点的下标
    private int index = 0;
    private void Awake()
    {
        for (int i = 0; i < curWaveDistanceFactor.Length; i++)
        {
            curWaveDistanceFactor[i] = WaveDistanceFactor;
        }
        for (int i = 0; i < curWaveDistance.Length; i++)
        {
            curWaveDistance[i] = 0;
        }
        for (int i = 0; i < curWaveDistanceFactor.Length; i++)
        {
            curWaveDistanceFactor[i] = float.MinValue;
        }
        index = 0;
    }
    private void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if (material != null)
        {
            for (int i = 0; i < wavPoses.Length; i++)
            {
                curWaveDistance[i] = (Time.time - waveStartTime[i]) * curWaveDistanceFactor[i];
            }
            m_Material.SetFloatArray("_CurWaveDistance", curWaveDistance);
            m_Material.SetVectorArray("_WaveStartPoses", wavPoses);

            m_Material.SetFloat("_WaveSpeed", WaveSpeed);
            m_Material.SetFloat("_WaveStrength", WaveStrength);
            m_Material.SetFloat("_WaveLength", WaveLength);

            m_Material.SetFloat("_WaveStrengthFallFactor", _WaveStrengthFallFactor);
            m_Material.SetFloat("_WaveWidth", WaveWidth);
            //m_Material.SetVector("_WaveStartPos", wavePos);
            Graphics.Blit(source, destination, m_Material);
        }
        else
        {
            Graphics.Blit(source, destination);
        }
    }
    private void Update()
    {
        if (Input.GetMouseButtonDown(0))
        {
            if (index == 9)
            {
                index = 0;
            }
            AddWavePos(index);
            index++;
        }

        //Debug.Log(waveStartTime);
    }
    /// <summary>
    /// 点击屏幕增加一个水波产生的原点
    /// </summary>
    /// <param name="i">水波点的下标</param>
    void AddWavePos(int i)
    {
        Debug.Log("点击屏幕一次");
        float timer = 0;
        curWaveDistanceFactor[i] = WaveDistanceFactor;
        //Input.mousePostion 获得鼠标点击位置的屏幕像素空间坐标
        Vector2 mousePos = Input.mousePosition;
        wavePos = new Vector4(mousePos.x / Screen.width, mousePos.y / Screen.height, 0, 0);
        wavPoses[i] = wavePos;
        //水波产生
        waveStartTime[i] = Time.time;
        while (timer <= 2)
        {
            curWaveDistanceFactor[i] += 0.2f * Time.deltaTime;
            timer += Time.deltaTime;
        }
    }
}
