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
// oppure, visto che stiamo calcolando la risposta all'impulso del nostro ARMA, possiamo vederla come: quanto il nostro ARMA amplifica o attenua una componente in ingresso alla frequenza di Nyquist.

~bin64R = Array.fill(256, {|i| ((pi/2)*i).cos});
~bin64I = Array.fill(256, {|i| (-pi/2*i).sin});
// il bin 64 ha anche una parte immaginaria perché la fase avanza di pi/2:
(~ir*~bin64R).sum;
(~ir*~bin64I).sum;
// modulo coeff complesso DFT:
(((~ir*~bin64R).sum).pow(2)+((~ir*~bin64I).sum).pow(2)).sqrt;

(
~freqAng = {|k|
    var omega, real, imm, scalReal, scalImm, mod;

	omega = (2*pi*k)/256;
	real = Array.fill(256, {|i| (omega*i).cos});
    imm = Array.fill(256, {|i| (omega.neg*i).sin});
	scalReal = (~ir*real).sum;
	scalImm = (~ir*imm).sum;
	mod = (scalReal.pow(2) + scalImm.pow(2)).sqrt;
	mod;
};
)

// Funzione di trasferimento dell'IR di questa ARMA (guadagno del sistema fino a nyquist)
~spectrum = Array.fill(129, {|i| ~freqAng.value(i)});
~spectrum.plot;

// confronto modulo teorico
(
~modTeorico = {|beta, omega, coeffAR1, coeffAR2|
	var modT, modNum, modDen;

	modNum = ((1 + (beta*omega.cos)).pow(2) + (beta.neg*omega.sin).pow(2)).sqrt;
	modDen = ((1-(coeffAR1*omega.cos)-(coeffAR2*(2*omega).cos)).pow(2) + (coeffAR1*omega.sin+(coeffAR2*(2*omega).sin)).pow(2)).sqrt;
	modT = modNum/modDen;
	modT
}
)
~modTeorico.value(0.5, pi/2, 1.5, -0.7);
~theoreticalSpectrum = Array.fill(129, {|k| ~modTeorico.value(0.5, (2*pi*k)/256, 1.5, -0.7);});

~error = ~spectrum - ~theoreticalSpectrum;
~error.plot;
~error.abs.maxItem;
~error.abs.mean;
~error.squared.mean.sqrt;



