#pragma header

// Rim light + "Adjust Color" for characters.
// Optimized: the 64 step smoothing loop is gone, and only pixels that can actually receive light are checked.

// frame.left, frame.top, frame.right, frame.bottom
uniform vec4 uFrameBounds;

uniform float ang;
uniform float dist;
uniform float str;
uniform float thr;

// need to account for rotated frames... oops
uniform float angOffset;

uniform sampler2D altMask;
uniform bool useMask;
uniform float thr2;

uniform vec3 dropColor;
uniform float lightOpacity;

uniform float hue;
uniform float saturation;
uniform float brightness;
uniform float contrast;

// 0 = hard edges, anything above = smooth edges
uniform float AA_STAGES;

const vec3 grayscaleValues = vec3(0.3098039215686275, 0.607843137254902, 0.0823529411764706);

vec3 applyHSBCEffect(vec3 color)
{
	// Brightness
	color += brightness / 255.0;

	// Hue
	float angle = radians(hue);
	vec3 luma = vec3(dot(color, vec3(0.213, 0.715, 0.072)));
	vec3 turned = vec3(
		dot(color, vec3(-0.213, -0.715, 0.928)),
		dot(color, vec3(0.143, 0.140, -0.283)),
		dot(color, vec3(-0.787, 0.715, 0.072)));
	color = luma + (color - luma) * cos(angle) + turned * sin(angle);

	// Contrast
	float amount = contrast > 0.0 ? 1.0 + 0.086078159 * (exp(0.0476454 * contrast) - 1.0) : 1.0 + contrast * 0.01;
	color = clamp((color - 0.25) * amount + 0.25, 0.0, 1.0);

	// Saturation
	amount = 1.0 + saturation * (saturation > 0.0 ? 0.03 : 0.01);
	return clamp(mix(vec3(dot(color, grayscaleValues)), color, amount), 0.0, 1.0);
}

// 1 when the pixel is bright enough to be lit, 0 for the dark outlines
float bright(vec2 uv)
{
	float limit = thr;
	if (useMask && texture2D(altMask, uv).b > 0.0) limit = thr2;
	vec4 col = texture2D(bitmap, uv);
	return col.a > 0.0 && dot(col.rgb, vec3(0.3098, 0.6078, 0.0823)) > limit ? 1.0 : 0.0;
}

void main()
{
	vec2 uv = openfl_TextureCoordv;
	vec4 col = texture2D(bitmap, uv);

	// Empty pixels stay empty
	if (col.a <= 0.0)
	{
		gl_FragColor = vec4(0.0);
		return;
	}

	vec3 outColor = applyHSBCEffect(col.rgb / col.a);

	// Animate atlas characters have no real frame, their picture fills the whole texture.
	// A drawn pixel is always inside its frame, so if it isn't, the frame is wrong: use the whole texture.
	// Without this every pixel counted as an edge and the character turned white.
	vec2 pixel = 1.0 / openfl_TextureSize;
	vec4 area = uFrameBounds;
	if (uv.x < area.x - pixel.x || uv.y < area.y - pixel.y || uv.x > area.z + pixel.x || uv.y > area.w + pixel.y)
		area = vec4(0.0, 0.0, 1.0, 1.0);

	// Is there something between this pixel and the light?
	float direction = ang + angOffset;
	vec2 checked = uv + vec2(cos(direction), -sin(direction)) * dist * pixel;
	float covered = 0.0;
	if (checked.x > area.x && checked.y > area.y && checked.x < area.z && checked.y < area.w)
		covered = texture2D(bitmap, checked).a;

	float light = (1.0 - covered) * str * lightOpacity;
	if (light > 0.0)
	{
		// Areas under the threshold dont get the light (mainly the outlines)
		float intensity = bright(uv);
		if (AA_STAGES > 0.0)
		{
			// the same four points the old loop ended up using
			intensity += bright(uv + vec2(-0.5, -0.5) * pixel)
				+ bright(uv + vec2(0.424439, -0.221963) * pixel)
				+ bright(uv + vec2(-0.003373, 0.33572) * pixel)
				+ bright(uv + vec2(0.34504, 0.403443) * pixel);
			intensity *= 0.2;
		}
		outColor = mix(outColor, dropColor, light * intensity);
	}

	gl_FragColor = vec4(outColor * col.a, col.a);
}
