struct Params {
    screen_size: vec2<f32>,
    scroll_offset: vec2<f32>,
    flags: u32,
    _pad: u32,
}

struct BackgroundParams {
    rect: vec4<f32>,
    color: vec4<f32>,
    clip: vec4<f32>,
    rotation: vec4<f32>,
    offset_depth: vec4<f32>,
}

@group(0) @binding(0)
var<uniform> params: Params;

@group(2) @binding(0)
var<uniform> background: BackgroundParams;

struct BackgroundVertexOutput {
    @builtin(position) position: vec4<f32>,
    @location(0) @interpolate(flat) color: vec4<f32>,
    @location(1) @interpolate(flat) clip: vec4<f32>,
}

@vertex
fn vs_background(
    @builtin(vertex_index) vid: u32,
) -> BackgroundVertexOutput {
    var output: BackgroundVertexOutput;

    let corner = vec2<f32>(
        f32(vid & 1u),
        f32((vid >> 1u) & 1u),
    );

    let position = background.rect.xy
        + corner * background.rect.zw;

    let origin = background.rotation.zw;
    let relative = position - origin;

    let rotated = vec2<f32>(
        background.rotation.x * relative.x
            - background.rotation.y * relative.y,
        background.rotation.y * relative.x
            + background.rotation.x * relative.y,
    ) + origin;

    let screen = rotated
        + params.scroll_offset
        + background.offset_depth.xy;

    let ndc = vec2<f32>(
        screen.x / params.screen_size.x * 2.0 - 1.0,
        -(screen.y / params.screen_size.y * 2.0 - 1.0),
    );

    output.position = vec4<f32>(
        ndc,
        background.offset_depth.z,
        1.0,
    );

    output.color = background.color;
    output.clip = background.clip;

    return output;
}

@fragment
fn fs_background(
    input: BackgroundVertexOutput,
) -> @location(0) vec4<f32> {
    let position = input.position.xy;

    if position.x < input.clip.x
        || position.y < input.clip.y
        || position.x >= input.clip.z
        || position.y >= input.clip.w
    {
        discard;
    }

    var rgb = input.color.rgb;

    if (params.flags & 2u) != 0u {
        rgb = pow(rgb, vec3<f32>(2.2));
    }

    let alpha = input.color.a;

    return vec4<f32>(rgb * alpha, alpha);
}