using UnityEngine;

public class Impact : MonoBehaviour
{
    public float health = 100;
    public Color original;

    void OnCollisionEnter2D(Collision2D hit)
    {
        float speed = Mathf.Abs(Vector2.Dot(hit.relativeVelocity, hit.GetContact(0).normal));
        if (speed <= 6 || health <= 0) return;
        Damage((speed - 6) * 9);
    }

    public void Damage(float amount)
    {
        if (health <= 0) return;
        health = Mathf.Max(0, health - amount);
        GetComponent<SpriteRenderer>().color = Color.Lerp(Color.red, original, health / 100);
        if (health == 0)
        {
            var joint = GetComponent<HingeJoint2D>();
            if (joint) Destroy(joint);
        }
    }
}
