# Shivansh Bagri · Selected engineering projects

I’m pursuing an M.Tech in VLSI Design at NIT Hamirpur. These notes cover academic work in device simulation, CMOS design and embedded systems. The separate [RTL examples](../README.md) include reproducible tests.

## CMOS gate design and layout

I designed an inverter, NAND and NOR gates in DSCH, created layouts in Microwind and ran design rule checks. I measured propagation delay, rise and fall times, power and area. Sentaurus TCAD supported the device-level simulations.

## FinFET simulation

I used Sentaurus TCAD to simulate a FinFET and study its electrical behaviour and short-channel effects. This provided a reference for the gate-all-around comparison.

## Gate-all-around FET simulation

I modelled a GAA FET in Sentaurus TCAD and compared its electrical characteristics with the FinFET. The comparison focused on how the gate geometry affects device behaviour.

## Piezoelectric energy harvesting

I built a circuit that takes a piezoelectric signal through rectification, voltage regulation and storage. The three stages separate energy capture from the task of supplying a usable output.

## Voice-controlled robot

I built a microcontroller-based robot with speech recognition, wireless control and obstacle detection. This project is separate from Khetvaani’s proposed farm rover.

## Smart mirror

I built a mirror that displays live information and responds to voice commands. The interface lets a user ask for information without touching the display.

The original layouts, measurement files and firmware are outside this repository. These summaries make no quantitative performance claims.
