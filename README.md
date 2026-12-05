# Mouse Control (Plasma)

A KDE Plasma 6 panel widget: the KDE counterpart of the
[Mouse Control GNOME extension](https://github.com/jvjacq/mouse-control).

It is an expanding panel spacer, sized the same way as Plasma's own spacer so
centred widgets stay centred, whose empty space reacts to clicks:

- Left-click to minimize the focused window
- Right-click to close the focused window

Each action can be turned off in the widget's settings (in panel edit mode).
Clicks are ignored while the panel is being edited.

## Installation

```bash
kpackagetool6 -t Plasma/Applet -i package      # first install
kpackagetool6 -t Plasma/Applet -u package      # update
```

Then enter panel edit mode, add **Mouse Control Spacer**, and use it in place
of the stock Panel Spacer.

## License

GPL-2.0
