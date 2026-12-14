# Direct cladding

Adds the **Direct cladding** operation to ENCY: an additive toolpath built straight from the curves you give it. Slice
the part into layer curves in any CAD system, and the operation turns them into tool movements at the given feeds,
in the order and with the links between curves that you choose.

## What you need

- ENCY 3.
- The deposition curves, sliced into layers or drawn as continuous curves, in the project.

## Getting started

1. Install this extension from **Start page → Extensions** and restart ENCY.
2. Open a project with the curves and add the **Direct cladding** operation from the **Additive** section.
3. Add the curves to the operation's job assignment.
4. Choose the printing strategy, the sorting and the links, then calculate.

**Planar** groups the layer curves by feature or by layer. **Helical** follows continuous curves as they are. Every
parameter has a hint with a picture in the operation's parameters.

See the documentation pages of this extension for details.

## Source code

[EncySoftware/DirectCladdingOperation](https://github.com/EncySoftware/DirectCladdingOperation): an example of
generating a toolpath through the ENCY CAM API.
