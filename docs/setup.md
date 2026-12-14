# Setting up

## 1. Install the extension

1. In ENCY, open **Start page → Extensions**.
2. Find **Direct cladding** and press **Install**.
3. Restart ENCY.

After the restart the **Direct cladding** operation is in the **Additive** section of the operations list.

## 2. Prepare the curves

The operation builds the toolpath only from curves, so prepare them in CAD before calculating:

- for the **Planar** strategy, slice the part into layers: one or more curves at each Z level;
- for the **Helical** strategy, draw the continuous curves the tool should follow.

Then add the curves to the operation's job assignment.

## 3. Pick the tool and calculate

The operation works with an additive tool. Choose the tool, set the feeds, the strategy and the links
([Parameters](parameters.md)), and calculate.

## Removing the extension

Open **Start page → Extensions**, find **Direct cladding** among the installed extensions and press **Uninstall**,
then restart ENCY.
