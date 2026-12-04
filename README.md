# dlc-freezing-classifier-begin
This code is for the first step frame-by-frame classification for freezing behaviour based on DeepLabCut output.

> Associated publication: In preparation. Citation will be added upon publication

## Overview

The script `fp_hard_margin.m` reads DLC output `.csv` files and labels each frame as freezing (1) or non-freezing (0).

1. Compute frame-to-frame Euclidean displacement (pixels/frame) for six body parts: nose, left ear, right ear, neck, body center, tailbase.
2. Use the tailbase as a reference with a fixed threshold (`tail_thr`, default 2 px/frame).
3. For each body part, scale the threshold by the ratio of its baseline displacement to the tailbase baseline displacement. The baseline is the mean displacement of the N lowest-displacement frames, where N is the number of frames with tailbase displacement below `tail_thr`. Thresholds are computed separately for each video.
4. A frame is classified as freezing only when all six body parts are below their respective thresholds.
5. Frames with a left–right ear displacement difference < 0.05 px are also labeled freezing (to capture small head tremors during immobility).

Minimum bout duration / bout merging is **not** part of this script.

## Requirements

- MATLAB [R2025b]
- Input: DLC output `.csv` files (one per video)

## Input format

Each `.csv` is a standard DLC output. The script assumes the following column order (set in `body_parts`):

| Body part | x column | y column |
|---|---|---|
| Nose | 2 | 3 |
| Left Ear | 5 | 6 |
| Right Ear | 8 | 9 |
| Neck | 11 | 12 |
| Body Center | 14 | 15 |
| Tailbase | 17 | 18 |

Coordinates are in pixels (video resolution 640 x 480; about 24.8 px/cm in our setup). If your DLC project uses a different body-part order, edit `body_parts`.

## Usage

1. Put the DLC `.csv` files in one folder.
2. Open `fp_hard_margin.m` and set:
   - `data_folder` — path to the folder containing the `.csv` files
   - `framerate` — video frame rate (8 fps in our recordings)
   - `tail_thr` — tailbase threshold in px/frame (default 2)
3. Run the script.

## Output

For each input file, `<input_name>_output.csv` is written with three columns:

| Column | Meaning |
|---|---|
| 1 | Frame index |
| 2 | Freezing label (1 = freezing, 0 = non-freezing) |
| 3 | Time (s) |

The script also plots the freezing trace for each video. The freezing ratio of each video is stored in `f_ratio_all`.

## Example data

`example_data/` contains a short DLC output file for testing. [Describe.]

## Notes and limitations

- The scaling thresholds are data-driven and computed per video.
- No likelihood-based exclusion is applied in this script; use pre-filtered DLC coordinates (default filter settings).
- The 2 px/frame threshold was chosen by comparison with manual scoring (tested: 1, 2, 4 px).

## Citation

If you use this code, please cite this repository (see CITATION.cff). A citation for the associated manuscript will be added upon publication

Please also cite DeepLabCut: Mathis et al., 2018, Nature Neuroscience; Nath et al., 2019, Nature Protocols.

## License

[MIT] — see `LICENSE`.

## Contact

[Lingjun Jin, jinlingjun1510@outlook.com]
