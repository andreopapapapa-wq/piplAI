using UnityEngine;

public class Workshop : MonoBehaviour
{
    Camera view;
    Sprite tile;
    TargetJoint2D grip;
    Transform items;
    int mode;
    readonly string[] labels = { "Тянуть", "Манекен", "Ящик", "Груз", "Удалить", "Пистолет", "Дробовик", "Сброс" };
    float Bar => Screen.height * .13f;

    void Start()
    {
        view = new GameObject("View").AddComponent<Camera>();
        view.transform.position = new Vector3(0, 0, -10);
        view.orthographic = true;
        view.orthographicSize = 5;
        view.clearFlags = CameraClearFlags.SolidColor;
        view.backgroundColor = new Color(.06f,.10f,.16f);
        var tex = Texture2D.whiteTexture;
        tile = Sprite.Create(tex, new Rect(0,0,tex.width,tex.height), Vector2.one * .5f, tex.width);
        float w = 5 * view.aspect;
        Block(transform, 0,-4.6f,2*w,1,Color.gray,0);
        foreach (int side in new[]{-1,1})
            Block(transform,side*(w+.45f),0,1,12,Color.gray,0);
        ResetRoom();
    }

    Rigidbody2D Block(Transform root,float x,float y,float w,float h,Color color,float mass)
    {
        var obj = new GameObject("Block");
        obj.transform.SetParent(root);
        obj.transform.position = new Vector2(x,y);
        obj.transform.localScale = new Vector3(w,h,1);
        var r = obj.AddComponent<SpriteRenderer>();
        r.sprite = tile;
        r.color = color;
        obj.AddComponent<BoxCollider2D>();
        if (mass == 0) return null;
        var body = obj.AddComponent<Rigidbody2D>();
        body.mass = mass;
        body.collisionDetectionMode = CollisionDetectionMode2D.Continuous;
        body.interpolation = RigidbodyInterpolation2D.Interpolate;
        return body;
    }

    void ResetRoom()
    {
        if (items) Destroy(items.gameObject);
        items = new GameObject("Items").transform;
        Doll(new Vector2(-1,-2.5f));
        Block(items,2,-3,1,1,Color.yellow,3);
        mode = 0;
    }

    void Doll(Vector2 p)
    {
        var root = new GameObject("Dummy").transform;
        root.SetParent(items);
        Rigidbody2D Part(float x,float y,float w,float h, Rigidbody2D parent = null,float pivot = 0)
        {
            Color paint = parent ? new Color(.45f,.86f,.83f) : new Color(.2f,.55f,.76f);
            var b = Block(root,p.x+x,p.y+y,w,h,paint,w*h*6);
            b.gameObject.AddComponent<Impact>().original = paint;
            if (parent)
            {
                var j = b.gameObject.AddComponent<HingeJoint2D>();
                j.connectedBody = parent;
                j.autoConfigureConnectedAnchor = false;
                Vector2 point = p + new Vector2(x,pivot);
                j.anchor = b.transform.InverseTransformPoint(point);
                j.connectedAnchor = parent.transform.InverseTransformPoint(point);
                j.limits = new JointAngleLimits2D { min = -65, max = 65 };
                j.useLimits = true;
            }
            return b;
        }
        var chest = Part(0,0,.62f,.9f);
        Part(0,.73f,.48f,.5f,chest,.46f);
        foreach (int s in new[]{-1,1})
        {
            var thigh = Part(s*.17f,-.72f,.28f,.5f,chest,-.46f);
            Part(s*.17f,-1.25f,.26f,.52f,thigh,-.98f);
            var arm = Part(s*.46f,.15f,.21f,.5f,chest,.37f);
            Part(s*.46f,-.38f,.2f,.5f,arm,-.11f);
        }
    }

    float readyAt;

    void Shoot(Vector2 target, bool spread)
    {
        if (Time.time < readyAt) return;
        Vector2 origin = new Vector2(-5 * view.aspect + .6f, 1);
        Vector2 aim = (target - origin).normalized;
        if (aim == Vector2.zero) return;
        readyAt = Time.time + (spread ? .7f : .2f);
        int radius = spread ? 3 : 0;
        for (int i = -radius; i <= radius; i++)
        {
            Vector2 dir = Quaternion.Euler(0,0,i * 3f) * (Vector3)aim;
            var hit = Physics2D.Raycast(origin, dir, 40);
            if (hit.rigidbody)
            {
                hit.rigidbody.AddForceAtPosition(dir * (spread ? 2 : 6), hit.point, ForceMode2D.Impulse);
                var part = hit.rigidbody.GetComponent<Impact>();
                if (part) part.Damage(spread ? 20 : 40);
            }
            float length = hit.collider ? hit.distance : 40;
            var flash = new GameObject("Tracer");
            flash.transform.SetParent(items);
            flash.transform.position = origin + dir * length * .5f;
            flash.transform.right = dir;
            flash.transform.localScale = new Vector3(length,.025f,1);
            var line = flash.AddComponent<SpriteRenderer>();
            line.sprite = tile;
            line.sortingOrder = 2;
            line.color = spread ? Color.yellow : Color.cyan;
            Destroy(flash,.08f);
        }
    }

    void Update()
    {
        Vector2 screen = Input.mousePosition;
        Vector2 p = view.ScreenToWorldPoint(screen);
        if (grip)
        {
            if (Input.GetMouseButton(0)) grip.target = p;
            else Destroy(grip);
        }
        if (!Input.GetMouseButtonDown(0) || screen.y >= Screen.height-Bar) return;
        if (mode == 5 || mode == 6) Shoot(p, mode == 6);
        else if (mode == 1) Doll(p);
        else if (mode == 2) Block(items,p.x,p.y,1,1,Color.yellow,3);
        else if (mode == 3) Block(items,p.x,p.y,.65f,.65f,new Color(.95f,.42f,.16f),18);
        else
        {
            var hit = Physics2D.OverlapPoint(p);
            if (!hit || !hit.attachedRigidbody) return;
            if (mode == 4)
            {
                Destroy(hit.transform.parent == items ? hit.gameObject : hit.transform.parent.gameObject);
                return;
            }
            grip = hit.gameObject.AddComponent<TargetJoint2D>();
            grip.autoConfigureTarget = false;
            grip.anchor = hit.transform.InverseTransformPoint(p);
            grip.target = p;
            grip.maxForce = 3500;
            grip.frequency = 6;
        }
    }

    void OnGUI()
    {
        float width = Screen.width / (float)labels.Length;
        var style = new GUIStyle(GUI.skin.button) { fontSize = (int)Mathf.Min(width/5,Bar*.45f) };
        for (int i=0;i<labels.Length;i++)
        {
            GUI.backgroundColor = i == mode ? Color.cyan : Color.white;
            if (!GUI.Button(new Rect(width*i,0,width,Bar),labels[i],style)) continue;
            if (i == 7) ResetRoom();
            else mode = i;
        }
        GUI.backgroundColor = Color.white;
    }
}
