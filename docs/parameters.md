# Parameters

Every parameter below also has a hint with a picture in the operation's parameters.

## Printing strategy

- **Planar** processes the layer curves by feature or by layer. **Sorting** sets the processing order, can split
  features into batches and moves the start points of closed curves.
- **Helical** follows the supplied continuous curves. A curve whose start is above its end is reversed to run upward.
  This strategy does not make a helix from planar contours.

## Sorting

- **Sorting** (Planar only): **ByFeature** processes the curves of one feature together, features are found by their
  bounding boxes. **ByLayer** processes the curves of one Z level together.
- **Split by layers** (ByFeature only): with **Count** greater than 1, the operation takes that many consecutive curves
  from each feature in one batch and alternates between the features. Count 1 leaves the features unsplit.
- **Allow reverse direction** (Planar only): lets the operation reverse closed curves. Open curves keep their
  direction. Turn it off when the direction of the closed contours must stay as drawn.
- **Optimize order**: reorders curves or groups by proximity to shorten the travel between them. Off keeps the order
  of the grouping, or the input order for Helical.

## Start point

**Change start point** (Planar only) places the start points of closed curves:

- **Do not change** keeps the start points of the input curves;
- **Nearest** starts the first closed curve at the point nearest to the machine start position, and each next curve
  near the previous start point;
- **Manually** does the same from the **Point** you set. The point does not have to lie on a curve.

## Links

- **First link type** and **Last link type**: how the tool approaches the first curve and leaves the last one.
- **Short link** sets the distance between curves, absolute or in percent of the tool diameter, below which
  **Short link type** is used; at that distance and above, **Long link type** is used.

Each link type is one of: a direct link, through the clearance level, or by a vertical clearance above the curve end.
That vertical clearance is the **Rapid distance**: an offset above the curve end, not an absolute Z level.
