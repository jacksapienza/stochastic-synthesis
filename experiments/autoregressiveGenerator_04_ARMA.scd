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

// validazione deterministica:

(
Routine({
	f=Buffer.alloc(s, 3, 1);
	g=Buffer.alloc(s, 256, 1);
	s.sync;
	f.setn(0,[0, 0, 0]);
	s.sync;

"Buffer ready!".postln;
{
	var innov, innovVal, r, theta, beta, dur, coeffAR1, coeffAR2;
	var amp, oldAmp, ampVal, writeAmp, writeBuf, oldInnov, writeInnov, result;
		var trig = Impulse.kr(100);
		/*r = 0;
		theta = 0;
		dur = 0.001;*/
		//beta = 0.5;
		coeffAR1 = 1.5;
		coeffAR2 = -0.7;
		beta = 0.5;

		amp = Dbufrd(f, Dseq([0, 1], inf));
		oldAmp = Dbufrd(f, Dseq([1, 0], inf));
		oldInnov = Dbufrd(f, 2)*beta; // Moving Average
		//innov = Dwhite(-0.1, 0.1, inf);
		innov = Dseq([1, Dseries(0, 0, inf)], 1);


		writeInnov = Dbufwr(innov, f, 2);
		//coeffAR1 = 2*r*(theta.cos);
		//coeffAR2 = r.squared.neg;
		ampVal = (coeffAR1*amp)+(coeffAR2*oldAmp) + oldInnov + writeInnov;


		writeAmp = Dbufwr(ampVal, f, Dseq([1, 0], inf));
		writeBuf = Dbufwr(writeAmp, g, Dseries(0, 1, 256));

		result = Demand.kr(trig, 0, writeBuf);
		result.poll(trig, "MA");

		//DemandEnvGen.ar(writeAmp, dur, shape: 1)!2;
	}.play;
}).play(AppClock);
)
~nyq = Array.fill(256, {|i| (-1).pow(i)});
g.getn(0, 256, {|values| ~ir = values;});
~ir.postln;
~ir.size;
~ir.plot;
~ir.sum;
//H(1) =
(1.5)/((1-1.5)+0.7) // la risposta in frequenza dell'ARMA è = alla somma della risposta all'impulso
(~ir*~nyq).sum; // prodotto scalare, Nyquist nella DFT. Quanto nella nostra risp all'impulso Nyquist è presente.
// oopure, visto che stiamo calcolando la risposta all'impulso del nostro ARMA, possiamo vederla come: quanto il nostro ARMA amplifica o attenua una componente in ingresso alla frequenza di Nyquist.

