# Your first MOSFET

This is an educational drawing, separate from the digital graphics chip.
SiliWiz uses a simplified process and its files must not be submitted as a
foundry-ready transistor design.

## Open the completed drawing

1. Open https://app.siliwiz.com/?preset=nmosfet_start.
2. Click **Load** and select `my-nmos.json` from this folder.
3. Click **Cross Section & DRC**. It should report **DRC OK**.
4. Move the vertical slider until the horizontal slice crosses the two contacts.
5. Click **Simulation** to view the voltage and current traces.

The saved drawing was checked in SiliWiz revision e3863bb on 11 December 2026:
DRC OK, one extracted NMOS, width 11.25 um and length 2.7 um.
The current trace stays near zero initially and rises as the gate voltage rises.

## What each part does

| Part | Meaning |
| --- | --- |
| Yellow striped substrate | Body of the transistor |
| Purple n diffusion on either side of the gate | Source and drain |
| Red polysilicon strip | Gate that controls the conductive channel |
| Green contacts | Connections between silicon/poly and metal |
| Blue metal pads | Electrical terminals |
| Left `vss` | Source connected to ground |
| Right `vdd` | Drain connected to the test supply |
| Bottom `in` | Gate connected to a changing test voltage |
| Separate bottom-right `vss` | Body contact connected to ground |

## Draw it from the beginning, if you want to watch each step

1. Open the starter above and keep its existing body contact.
2. Select **n diffusion** by clicking its text, then drag a wide rectangle.
3. Select **polysilicon** and drag a narrow vertical strip all the way across the
   rectangle, extending past both edges. This is the gate.
4. Select **metal1 via**. Draw one contact on the left diffusion region, one on
   the right, and one on the portion of gate outside the diffusion.
5. Select **metal1** and cover each contact with a slightly larger metal pad.
6. Click a metal pad and choose **Set Label**. Label the left pad `vss`, right
   `vdd`, and gate pad `in`. Keep the existing body pad labelled `vss`.
7. Select **Cross Section & DRC** and fix any indicated geometric errors.
8. Select **Simulation**. Keep the starter's 0-to-5 V ramp for this educational
   model. It is not the voltage specification for the manufactured graphics chip.

The blue plot is gate voltage. The orange `i(vdd)*-1000` plot represents supply
current with sign reversed and converted from amperes to milliamperes. Its values
must be interpreted as current even though the shared plot axis says volts.
The horizontal axis is time; a ramp makes it possible to see turn-on as voltage
increases. This is a transient simulation, not a direct DC I-V plot.

You only need to choose whether you want a stronger/weaker example next; the
technical editing can be handled for you. No Verilog is involved in this lesson.

Official walkthrough: https://tinytapeout.com/guides/advanced-workshop/draw-a-mosfet-faster/
