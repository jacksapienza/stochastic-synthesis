// modello AR(2), parametrizzazione dei poli
// Time-Varying Autoregressive Models (TVAR)
(
Routine({

    d = Buffer.alloc(s, 3, 1);
    s.sync;

    d.setn(0, [0, 0, 0.001]);
    s.sync;

    "Buffer ready!".postln;

	{
	 var amp, coeffAR1, result, coeffAR2, innov, ampVal, writeAmp, oldAmp, writeOldAmp, index;
	 var trig, dur, coeffARdur, innovDur, durVal, writeDur, c;
	 var devStd, maxDevStd, a;
	 var r = 0.99;
	 var mediaDur = 0.01;
	 var fEventi = 1/mediaDur;
		var fNyquist = (fEventi/2).postln;
	 var freq = SinOsc.kr(3).range(30, 50);
     var theta = 2*pi*freq*mediaDur;

		//trig = Impulse.kr(10);
		amp = Dbufrd(d, Dseq([0, 1], inf));
		oldAmp = Dbufrd(d, Dseq([1, 0], inf));
		dur = Dbufrd(d, 2);

		coeffAR1 = 2*r*(theta.cos);
		coeffAR2 = r.squared.neg;
		coeffARdur = -0.99; //persistenza, prova 0.99; 0; -0.99; 0.5;
		devStd = 0.02; // 20 millisecondi
		maxDevStd = ((mediaDur*(1 - coeffARdur.abs))/(3*(1-(coeffARdur.pow(2)))).sqrt);
		devStd = devStd.min(maxDevStd*0.99); // limitare devStd in base al massimo ammissibile
		a = ((3*(devStd.pow(2)))*(1-(coeffARdur.pow(2)))).sqrt;
		innov = Dwhite(-0.3, 0.3, inf);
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

