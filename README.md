# AvNav Weather Route Viewer

An [AvNav](https://www.wellenvogel.net/software/avnav/docs/beschreibung.html?lang=en)
plugin that shows a route exported by weather-routing software on the chart,
together with the data the router computed for every waypoint: arrival time,
wind, boat speed, waves, tacks, engine and night legs. A boat marker moves
along the route with time, either live or stepped through by hand.

The plugin was created to display routes exported by [40kn Sail Router](https://www.40kn.com) 
but can also display GPX routes from other route planning software.

The route is drawn as a separate reference layer. AvNav's own active route is
never touched.

<img src="docs/screenshot.png" alt="Weather route with wind barbs, tack markers and the two widgets" width="360">

## Requirements

- AvNav on Linux/Raspberry Pi or Android, `release-20261102` or newer. On Linux
  the plugin also runs on older releases such as `release-20250822`.
- A GPX file whose route points carry a `<time>`, ideally with the
  [weather-routing extensions](#gpx-format).

## Getting started

Three steps from a fresh AvNav to a route on the chart. The first two are only
needed once.

### 1. Install the plugin

1. Download the zip file of the
   [latest release](https://github.com/pozoo/avnav-weather-route-viewer-plugin/releases/latest).
   Do not unpack it.
2. In AvNav open **Menu > Plugins**, click **Upload** and pick the zip file.

`user-weather-route-viewer` now appears in the list of plugins. On an older
AvNav without this upload, see [manual installation](#manual-installation).

### 2. Add the widgets

The plugin brings three widgets. They only show up once they are part of your
layout:

| Widget | What it does | Where it goes |
|---|---|---|
| **WRRouteLayer** | draws the route on the chart | on the map |
| **WRRouteControl** | selected time and waypoint, ◀ / ▶ to step through the route, **LIVE** to return to the current time | in a panel beside the chart |
| **WRRoutePoint** | the router's data for the current waypoint | in a panel beside the chart |

1. Open **Menu > Layouts** and click **Edit**. AvNav's own layouts are
   read-only, so it may ask for a new name first: enter one, e.g. `weather`,
   and click **Ok**. The map opens with a red border.
2. Add the route layer: click **On Map**, then **Add**. Click the **New Widget**
   line, choose **WRRouteLayer** and click **Insert**. Close the *Map Widgets*
   dialog with **Ok**.
3. Add the control: click an empty spot in the panel left of the chart. Click
   the **New Widget** line, choose **WRRouteControl** and click **Insert**.
4. Do the same for **WRRoutePoint**.
5. Click **Finished**, then **Ok** to save the layout.

The widgets work without any further settings; the [parameters](#parameters)
are there to adapt them. On other displays, select the same layout under
**Menu > Layouts**.

### 3. Upload a route

1. Open **Menu > CSS, JS, User Apps**, click **Upload file** in the **User
   Files** column and pick the `.gpx` file.
2. Go back to the map with **Menu > Navigation**. The route is there; move the
   chart to its area if you do not see it.

Do not import the file under **Routes**: AvNav strips the times and extensions
there.

## On the chart

The map layer shows the route line, a dot and the arrival time at every
waypoint, wind barbs for the true wind at the boat, a gold diamond at each tack or
gybe, dashed stretches where the router assumed engine, and the boat marker.
In live mode the marker sits where the boat should be right now. With ◀ / ▶
it jumps from waypoint to waypoint and the detail widget follows.

Times are shown in the browser's local time zone, like all other AvNav
widgets. Speeds and directions use AvNav's own formatters.

## Updating the route

Upload the new file the same way. By default the plugin shows the newest `.gpx`
in the user files, so the file name does not matter. To pin it to one file or a
group of files, set [`routeFile`](#parameters).

The plugin looks for a new or changed file each time the map opens and every 10
seconds while it is open. A route uploaded from another device therefore shows
up on its own; no reload is needed.

### Uploading from an iPhone

When AvNav runs on another machine, such as a Raspberry Pi, it takes the file
over HTTP. An iOS Shortcut can then upload a route straight from the phone:

1. New shortcut, action **Get File** (Files) with *Show Document Picker* on.
2. Action **Get Contents of URL**
   - URL - the compatibility form below works on every release, old and new:

     ```
     http://<avnav>/viewer/avnav_navi.php?request=upload&type=user&name=route.gpx&overwrite=true
     ```

     The 2026 builds also accept the shorter `/api` form, which the stable
     releases (20250822 and earlier) do not have:

     ```
     http://<avnav>/api/user/upload?name=route.gpx&overwrite=true
     ```

     Add the port if AvNav does not answer on 80, e.g. `http://<avnav>:8080/...`.
   - Method **POST**
   - Header `Content-Type` = `application/octet-stream`
   - Request Body **File** -> the output of *Get File*
3. Optional: **Show Notification** with the result (`{"status": "OK"}`).

Run it, pick the `.gpx`, done. Keep the name fixed and set the layer's
`routeFile` to it, so each upload replaces the route on the chart. Uploading
under a new name each time works too - set `routeFile` to a pattern such as
`R1_*.gpx` (or leave it empty) and the newest matching file is shown.

The body must be the raw file: a *Form* (multipart) body or the default
`application/x-www-form-urlencoded` makes the server consume the stream as
form fields and the request then hangs - this holds for both URLs above.
Without `overwrite=true` a second upload of the same name fails with 409;
the flag is compared as the literal `true`. Names may not start with `__`.

To check what arrived, list the user files (any release):

```
http://<avnav>/viewer/avnav_navi.php?request=list&type=user
```

To share the file into the shortcut instead, turn on **Show in Share Sheet**
in its details and make sure *Share Sheet Types* includes **Files**.

## Parameters

Set in the layout editor by clicking the widget.

**WRRouteLayer**

| Parameter | Default | Meaning |
|---|---|---|
| `routeFile` | empty | Name of the `.gpx` user file, exactly as listed. Wildcards (`*`, `?`) select the newest match, e.g. `R1_*.gpx`. Empty uses the newest `.gpx`. |
| `showBarbs` | on | Draw wind barbs along the route. |
| `routeLineColor` | `#00838f` | Colour of the route line - teal, the colour the barbs use as well. It is a setting of its own: change it and the barbs keep theirs. Clear it to use AvNav's route colour. |
| `barbSpacing` | 55 | Minimum distance between barbs, in pixels. |
| `showMetadata` | on | Draw tack/gybe markers and engine stretches. |

**WRRoutePoint** has one on/off switch per line: `showWp`, `showTime`,
`showGws`, `showGwd`, `showTws`, `showGust`, `showTwd`, `showTwa`, `showAws`,
`showAwa`, `showStw`, `showCtw`, `showSog`, `showCog`, `showSwh`, `showPeriod`,
`showWaveDir`, `showCurSpeed`, `showCurSet`, `showMotorSpeed`,
`showMotorBelowTws` and `showFlags`.
On by default: true wind (`TWS`, `Gust`, `TWD`, `TWA`), the boat's speed and
course through the water and over ground (`STW`, `CTW`, `SOG`, `COG`), the wave
height (`SWH`) and the tack/night/engine flags. Everything else is off, among it
the current lines (`Cur` = drift, `Set` = the direction it sets towards) - switch
those on for a route that carries current.

**WRRouteControl** has no parameters.

## GPX format

The plugin reads a `<rte>` (or, failing that, a `<trk>`) whose points carry a
`<time>` element and extensions in the namespace `urn:weather-router:gpx:2` 
such as those created by [40kn Sail Router](https://www.40kn.com):

```xml
<gpx xmlns="http://www.topografix.com/GPX/1/1" xmlns:wr="urn:weather-router:gpx:2">
  <metadata>
    <extensions>
      <wr:units tws="kn" twd="deg" swh="m" .../>
      <wr:motorSpeed>6</wr:motorSpeed>          <!-- optional route settings -->
    </extensions>
  </metadata>
  <rte>
    <rtept lat="54.4085" lon="11.0243">
      <time>2026-09-09T15:57:00Z</time>
      <extensions>
        <wr:forecast>  <!-- gws gwd gust swh wavePeriod waveDir curSpeed curSet -->
        <wr:boat>      <!-- tws twd stw sog ctw cog twa awa aws night engine maneuver -->
      </extensions>
    </rtept>
  </rte>
</gpx>
```

All fields are optional; missing values are shown as a dash. `night` and
`engine` are `0`/`1`, `maneuver` is a word such as `tack`.

`wr:units` names the unit of each field. Speeds can be in `kn`, `m/s`, `km/h` or
`mph` and are converted; without a unit, or with an unknown one, they are taken
as knots. Directions are always in degrees.

### Routes without the extensions

A plain GPX whose points carry only a position and a `<time>` - LuckGrib's
weather route export, for example - works too. The route line, the waypoint
dots and the arrival times are drawn as usual and the boat marker moves along
it; the heading then comes from the leg geometry instead of `cog`. There are
no barbs, maneuver markers or engine stretches, because there is no such data.

WRRoutePoint leaves out every line the route has no values for, rather than
showing a column of dashes: for a route like this it shows the waypoint number
and its time. A route that does carry the data is unaffected - there, the
switches in the layout editor decide as before.

## Troubleshooting

- **Nothing on the chart**: move the chart to the area of the route. Then check that a `.gpx` file is in the user files and
  that WRRouteLayer is in the layout's map widgets. A `routeFile` without
  wildcards must match the file name exactly (case included); a name that does
  not exist shows nothing rather than some other file.
- **Widgets missing**: they only appear after being added to a layout.
- The plugin logs messages prefixed `WR:` to the browser console, for example
  when no route file is found or a speed unit is unknown. AvNav only shows them
  when it is opened with `?log=1` at the end of the address
  (`…/avnav_viewer.html?log=1`).

## Manual installation

For older AvNav versions on Linux that cannot upload a plugin:

1. Unpack the release zip and copy the `weather-route-viewer` directory into
   AvNav's plugin directory:

   ```
   sudo cp -r weather-route-viewer /var/lib/avnav/plugins/
   ```

2. Restart AvNav and continue with [adding the widgets](#2-add-the-widgets).
