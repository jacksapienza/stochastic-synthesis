// modello AR(2)
// da una a due celle di memoria
// condizioni AR(2): coeffAR1 + coeffAR2 < 1; coeffAR2 - coeffAR1 < 1; coeffAR2 > -1
(
Routine({

    d = Buffer.alloc(s, 2, 1);
    s.sync;

    d.setn(0, [0, 0]);
    s.sync;

    "Buffer ready!".postln;

	{

	 var amp, coeffAR1, result, coeffAR2, innov, ampVal, writeAmp, oldAmp, writeOldAmp, index;
	 amp = Dbufrd(d, Dseq([0, 1], inf));
	 oldAmp = Dbufrd(d, Dseq([1, 0], inf));
	 coeffAR1 = 1.5;
	 coeffAR2 = -0.7;
	 innov = Dwhite(-0.1, 0.1, inf);
	 ampVal = (amp * coeffAR1) + (oldAmp * coeffAR2) + innov;
	 index = Dseq([1, 0], inf);
	 writeAmp = Dbufwr(ampVal, d, index);
     //result = Demand.kr(trig, 0, writeAmp);
	 DemandEnvGen.ar(writeAmp, 0.1, shape: 1);

	}.plot(2);
}).play(AppClock);
)




