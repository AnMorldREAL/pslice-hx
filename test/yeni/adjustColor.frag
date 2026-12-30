#pragma header

// this shader is a slighly edited recreation of the Animate/Flash "Adjust Color" filter,
// which was kindly provided and written by Rozebud https://github.com/ThatRozebudDude ( thank u rozebud :) )
// Adapted from Andrey-Postelzhuks shader found here: https://forum.unity.com/threads/hue-saturation-brightness-contrast-shader.260649/
// Hue rotation stuff is from here: https://www.w3.org/TR/filter-effects/#feColorMatrixElement
// Optimized: same result, without the matrices and without work on empty pixels.

uniform float hue;
uniform float saturation;
uniform float brightness;
uniform float contrast;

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
	vec3 gray = vec3(dot(color, vec3(0.3098039215686275, 0.607843137254902, 0.0823529411764706)));
	return clamp(mix(gray, color, amount), 0.0, 1.0);
}

void main()
{
	vec4 tex = flixel_texture2D(bitmap, openfl_TextureCoordv);

	// Empty pixels stay empty
	if (tex.a <= 0.0)
	{
		gl_FragColor = vec4(0.0);
		return;
	}

	// Colors come multiplied with alpha, undo that first so the edges don't get darker
	gl_FragColor = vec4(applyHSBCEffect(tex.rgb / tex.a) * tex.a, tex.a);
}
