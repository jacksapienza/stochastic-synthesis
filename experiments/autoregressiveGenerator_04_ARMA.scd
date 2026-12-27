// ARMA Autoregressive Moving Average
// Teniamo traccia anche dell'innovazione statistica che ha prodotto una determinata ampiezza
// durate fisse

(
Routine({
	f=Buffer.alloc(s, 3, 1);
	s.sync;
	f.setn(0,[0, 0, 0]);
	s.sync;

"Buffer ready!".postln;
{
	var innov, innovVal, r, theta, beta, dur, coeffAR1, coeffAR2;
	var amp, oldAmp, ampVal, writeAmp, oldInnov, writeInnov, result;
		//var trig = Impulse.kr(100);
		r = 0.98;
		theta = pi/8;
		dur = 0.001;
		beta = 0.5;

		amp = Dbufrd(f, Dseq([0, 1], inf));
		oldAmp = Dbufrd(f, Dseq([1, 0], inf));
		oldInnov = Dbufrd(f, 2)*beta; // Moving Average
		innov = Dwhite(-0.1, 0.1, inf);


		writeInnov = Dbufwr(innov, f, 2);
		coeffAR1 = 2*r*(theta.cos);
		coeffAR2 = r.squared.neg;
		ampVal = (coeffAR1*amp)+(coeffAR2*oldAmp) + oldInnov + writeInnov;

		writeAmp = Dbufwr(ampVal, f, Dseq([1, 0], inf));
		//result = Demand.kr(trig, 0, writeAmp);
		//result.poll(trig, "index");

		DemandEnvGen.ar(writeAmp, dur, shape: 1)!2;

	}.play;
}).play(AppClock);
)