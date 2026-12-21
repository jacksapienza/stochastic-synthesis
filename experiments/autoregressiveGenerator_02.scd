// modello AR(2) a durate fisse
// da una a due celle di memoria con buffer circolare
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
	 DemandEnvGen.ar(writeAmp, 0.05, shape: 1);

	}.plot(2);
}).play(AppClock);
)


// modello AR(2), durate AR(1)

(
Routine({

    d = Buffer.alloc(s, 3, 1);
    s.sync;

    d.setn(0, [0, 0, 0.001]);
    s.sync;

    "Buffer ready!".postln;

	{
	 var amp, coeffAR1, result, coeffAR2, innov, ampVal, writeAmp, oldAmp, writeOldAmp, index;
	 var trig, dur, coeffARdur, innovDur, durVal, writeDur, c, mediaDur;
	 var devStd, maxDevStd, a;

		//trig = Impulse.kr(10);
		amp = Dbufrd(d, Dseq([0, 1], inf));
		oldAmp = Dbufrd(d, Dseq([1, 0], inf));
		dur = Dbufrd(d, 2);
		mediaDur = 0.001;
		coeffAR1 = 1.5;
		coeffAR2 = -0.7;
		coeffARdur = -0.99; //persistenza, prova 0.99; 0; -0.99; 0.5;
		devStd = 0.02; // 20 millisecondi
		maxDevStd = ((mediaDur*(1 - coeffARdur.abs))/(3*(1-(coeffARdur.pow(2)))).sqrt);
		devStd = devStd.min(maxDevStd*0.99); // limitare devStd in base al massimo ammissibile
		a = ((3*(devStd.pow(2)))*(1-(coeffARdur.pow(2)))).sqrt;
		innov = Dwhite(-0.1, 0.1, inf);
		innovDur = Dwhite(a.neg, a, inf);
		c = mediaDur*(1-coeffARdur);
		ampVal = (amp * coeffAR1) + (oldAmp * coeffAR2) + innov;
		durVal = c + (dur * coeffARdur) + innovDur;
		index = Dseq([1, 0], inf);
		writeDur = Dbufwr(durVal, d, 2);
		writeAmp = Dbufwr(ampVal, d, index);
		//result = Demand.kr(trig, 0, writeDur);
		DemandEnvGen.ar(writeAmp, writeDur, shape: 1)*0.3!2;
	//result.poll(trig, "index");

	}.play;
}).play(AppClock);
)

