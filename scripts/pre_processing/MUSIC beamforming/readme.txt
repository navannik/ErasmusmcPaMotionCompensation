11-december-2014
================

Deze map bevat het DelayAndSum algoritme. Er zijn 3 versies beschikbaar
- GPU : DealyAndSumGPU
- CPU : DelayAndSUmCPU : multithreaded
- Matlab : DealyANdSumMatlab

het DelayAndSumTest script, leest uit de excel file de parameters (input sheet). Ooutput is de snelheidswinst en verschil tussen de GPU/CPU versie enerzijds tov de matlab versie

Voor de GPU en CPU versie is de 1e parameter welke GPU gekozen moet worden. Dit is altijd 1 (behalve op de GPUserver, daar kan het 2 worden, opvragen)

21-februari-2018
================

Nieuwe versies van delayAndSumCPU en delayAndSumGOU gemaakt, met Visual Studio 2015, Matlab R2016B en CUDA 9.1. Lijkt dat de gain van de CPU/GPU versies iets minder is gweorden maar kan door Matlab implementatie komen, geen absolute waardes

16-maart-2018
=============
Naar nieuwe repository geschreven general/beamforming/delayAndSum

21-maart-2018
=============
geschikt gemaake voor Mac, cmake file en delayAndSumTest, schrijven naar excel werkt niet op mac
