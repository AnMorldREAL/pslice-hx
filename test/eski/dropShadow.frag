#pragma header

// Soft top rim light (drop shadow style) for characters.
// All values below are set by dropShadow.lua

uniform vec4 uFrame;
uniform vec2 uDir;
uniform vec3 uColor;
uniform float uDist;
uniform float uStrength;
uniform float uThreshold;
uniform float uFalloff;
uniform float uDarken;

// Alpha of a point, 0 when it is outside the current animation frame,
// so neighbour frames in the spritesheet never leak in.
float frameAlpha(vec2 px)
{
	vec2 lo = step(uFrame.xy, px);
	vec2 hi = step(px, uFrame.xy + uFrame.zw);
	return texture2D(bitmap, px / openfl_TextureSize).a * lo.x * lo.y * hi.x * hi.y;
}

void main()
{
	vec2 px = openfl_TextureCoordv * openfl_TextureSize;
	vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);
	vec4 raw = texture2D(bitmap, openfl_TextureCoordv);

	if (raw.a <= 0.003 || color.a <= 0.003)
	{
		gl_FragColor = color;
		return;
	}

	// Walk toward the light: the closer the open edge, the brighter the pixel.
	vec2 side = vec2(-uDir.y, uDir.x) * uDist * 0.18;
	float open = 0.0;
	float s = 1.0;
	for (int i = 1; i <= 16; i++)
	{
		float t = float(i) / 16.0;
		open += 1.0 - frameAlpha(px + uDir * uDist * t + side * s * t);
		s = -s;
	}
	float rim = open / 16.0;
	rim = rim * rim * (3.0 - 2.0 * rim);

	// Keep black outlines dark.
	float lum = dot(raw.rgb / raw.a, vec3(0.299, 0.587, 0.114));
	rim *= smoothstep(uThreshold, uThreshold + 0.2, lum);

	// The light gets weaker toward the side facing away from it.
	vec2 rel = (px - uFrame.xy) / max(uFrame.zw, vec2(1.0)) - 0.5;
	float height = clamp(dot(rel, uDir) + 0.5, 0.0, 1.0);
	rim *= mix(1.0 - uFalloff, 1.0, height);

	vec3 base = color.rgb * (1.0 - uDarken * (1.0 - rim));
	vec3 lit = base + uColor * rim * uStrength * color.a;

	gl_FragColor = vec4(min(lit, vec3(color.a)), color.a);
}
