# How a release works

## Checklist

1. Compare each patch with the main definition.
2. Run the patch on a test schema.
3. Check for [invalid objects](#invalid-objects).

## Invalid objects

Changing a type or view can invalidate the packages that use it. Recompile them.

See also the [data flow](data-flow.md#processing).
