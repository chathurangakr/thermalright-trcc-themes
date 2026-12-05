# The `.tr` theme file format

These notes describe the layout of a `.tr` file as exported by Thermalright Control Center for a 320x240 display. They were worked out by inspecting an exported theme, so treat them as observations, not a specification. Other TRCC versions or display sizes may differ.

All numbers are little-endian. Strings are .NET `BinaryWriter` strings: a 7-bit-encoded length followed by UTF-8 bytes.

## Overall layout

| Part | Size | Contents |
|---|---|---|
| Magic | 4 bytes | `DD DC DD DC` |
| Config | variable | Text items and display settings (below) |
| Padding | 10240 bytes | All `DC` |
| Mask image | int32 length + bytes | A 320x240 PNG overlay. The themes here store a fully transparent one with the mask switched off |
| Frame count | int32 | Number of video frames `n` |
| Timestamps | `n` x int32 | Milliseconds, `floor((i + 1) * 1000 / 24)` for 24 fps |
| Frames | `n` x (int32 length + bytes) | Each frame is a 320x240 JPEG |

## Config block

| Field | Type | Notes |
|---|---|---|
| System info enabled | bool | `true` |
| Item count | int32 | Number of text items |
| Items | repeated | See next table |
| Background shown | bool | `true` |
| Transparent | bool | `false` |
| Rotation | int32 | `0` |
| UI mode | int32 | `1` |
| Mode | int32 | `0` |
| Overlay enabled | bool | `true` |
| Rect | 4 x int32 | `0, 0, 240, 320` |
| Mask shown | bool | `false` in these themes |
| Mask centre | 2 x int32 | `160, 120` |

## Text item

| Field | Type | Notes |
|---|---|---|
| Mode | int32 | `0` sensor value, `1` time, `2` weekday, `3` date, `4` fixed text |
| Sub-mode | int32 | Format variant. Observed: `1` for sensors, `2` for time (HH:mm), `3` for date (MM/dd), `0` otherwise |
| X, Y | 2 x int32 | Centre of the text, in pixels |
| Sensor group | int32 | See sensor table. `0` for non-sensor items |
| Sensor index | int32 | See sensor table. `0` for non-sensor items |
| Font name | string | For example `Microsoft YaHei` |
| Font size | float32 | In points |
| Font style | byte | `1` = bold |
| Font unit | byte | `3` = points |
| Charset | byte | `134` with Microsoft YaHei, `0` otherwise |
| Colour | 4 bytes | A, R, G, B |
| Text | string | Sample text for time/date/weekday, the text itself for fixed text, empty for sensors |

## Sensor slots

TRCC appends the unit itself (for example `57` + degree sign + `C`, `28%`, `5050MHz`).

| Group | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| `0` CPU | Temperature | Usage | Clock | Power |
| `1` GPU | Temperature | Usage | Clock | Power |
| `2` Memory | Temperature | Usage | Clock | Available |
| `3` Disk | Temperature | Activity | Read rate | Write rate |
| `4` Network | Upload rate | Download rate | Total up | Total down |
| `5` Fans | CPU fan | GPU fan | Fan 1 | Fan 2 |

Which physical sensor feeds each slot is chosen in TRCC's own settings.