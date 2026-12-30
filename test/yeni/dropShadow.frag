#pragma header

// Soft top rim light (drop shadow style) for characters.
// All values below are set by dropShadow.lua
// Optimized: the full 16 step walk only runs on pixels that are close to an edge.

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
float frameAlpha(vec2 uv, vec4 area)
{
	vec2 inside = step(area.xy, uv) * step(uv, area.zw);
	return texture2D(bitmap, uv).a * inside.x * inside.y;
}

void main()
{
	vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);
	vec4 raw = texture2D(bitmap, openfl_TextureCoordv);

	if (raw.a <= 0.003 || color.a <= 0.003)
	{
		gl_FragColor = color;
		return;
	}

	// Animate atlas characters have no real frame, their picture fills the whole texture.
	// A drawn pixel is always inside its frame, so if it isn't, the frame is wrong: use the whole texture.
	// Without this every pixel counted as an edge and the character turned white.
	vec2 px = openfl_TextureCoordv * openfl_TextureSize;
	vec4 frame = uFrame;
	if (px.x < frame.x - 1.0 || px.y < frame.y - 1.0 || px.x > frame.x + frame.z + 1.0 || px.y > frame.y + frame.w + 1.0)
		frame = vec4(0.0, 0.0, openfl_TextureSize);

	// Keep black outlines dark.
	float lum = dot(raw.rgb, vec3(0.299, 0.587, 0.114)) / raw.a;
	float rim = smoothstep(uThreshold, uThreshold + 0.2, lum);

	if (rim > 0.0)
	{
		// Walk toward the light: the closer the open edge, the brighter the pixel.
		vec2 pixel = 1.0 / openfl_TextureSize;
		vec4 area = vec4(frame.xy, frame.xy + frame.zw) * pixel.xyxy;
		vec2 ahead = uDir * uDist;
		vec2 side = vec2(-uDir.y, uDir.x) * uDist * 0.18;
		vec2 stepA = (ahead + side) * pixel / 16.0;
		vec2 stepB = (ahead - side) * pixel / 16.0;
		vec2 uv = openfl_TextureCoordv;

		// Four quick looks first: most pixels are deep inside the character and need no light.
		float solid = frameAlpha(uv + stepA * 5.0, area) + frameAlpha(uv + stepB * 10.0, area)
			+ frameAlpha(uv + stepA * 13.0, area) + frameAlpha(uv + stepB * 16.0, area);
		if (solid > 3.99)
			rim = 0.0;
		else
		{
			// the four looks above are already part of the 16 steps
			for (int i = 0; i < 6; i++)
			{
				float n = float(i) * 2.0;
				// odd steps 1 3 7 9 11 15, even steps 2 4 6 8 12 14
				float odd = n + 1.0 + (i > 1 ? 2.0 : 0.0) + (i > 4 ? 2.0 : 0.0);
				float even = n + 2.0 + (i > 3 ? 2.0 : 0.0);
				solid += frameAlpha(uv + stepA * odd, area) + frameAlpha(uv + stepB * even, area);
			}
			float open = 1.0 - solid / 16.0;
			rim *= open * open * (3.0 - 2.0 * open);

			// The light gets weaker toward the side facing away from it.
			vec2 rel = (px - frame.xy) / max(frame.zw, vec2(1.0)) - 0.5;
			rim *= mix(1.0 - uFalloff, 1.0, clamp(dot(rel, uDir) + 0.5, 0.0, 1.0));
		}
	}

	vec3 lit = color.rgb * (1.0 - uDarken * (1.0 - rim)) + uColor * (rim * uStrength * color.a);
	gl_FragColor = vec4(min(lit, vec3(color.a)), color.a);
}
