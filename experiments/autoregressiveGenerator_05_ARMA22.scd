// ARMA 2.2,
// x[n] = phi1*x[n-1] + phi2*x[n-2] + epsilon[n] + beta1*epsilon[n-1] + beta2*epsilon[n-2]

(
Routine({
	b = Buffer.alloc(s, 4, 1);
	s.sync;
	b.setn(0, [0, 0, 0, 0]);
	s.sync;
	"Buffer ready!".postln;
	{
		var coeffAR1, coeffAR2, r, beta1, beta2, theta;
		var amp, ampVal, oldAmp, dur, innov, innov_1, innov_2;
		var writeAmp, writeInnov;

		r = SinOsc.kr(16).range(0.01, 0.99);
		theta = SinOsc.kr(0.1).range(pi/16, pi);
		//theta = LFNoise2.kr(3).range(pi/32, pi);
		beta1 = SinOsc.kr(0.7).range(-2, 2);
		beta2 = SinOsc.kr(0.2).range(-1, 1);
		amp = Dbufrd(b, Dseq([0, 1], inf));
		oldAmp = Dbufrd(b, Dseq([1, 0], inf));
		innov_1 = Dbufrd(b, Dseq([2, 3], inf));
		innov_2 = Dbufrd(b, Dseq([3, 2], inf));
		innov = Dwhite(-0.1, 0.1, inf);
		writeInnov = Dbufwr(innov, b, Dseq([3, 2], inf));

		coeffAR1 = 2*r*(theta.cos);
		coeffAR2 = r.squared.neg;

		dur = 0.0001;

		ampVal = (coeffAR1*amp) + (coeffAR2*oldAmp) + (innov_1*beta1) + (innov_2*beta2) + writeInnov;
		// con innov_1 e innov_2 prima di writeInnov ho la catena corretta dei Demand

		writeAmp = Dbufwr(ampVal, b, Dseq([1, 0], inf));
		DemandEnvGen.ar(writeAmp, dur, shape: 1)!2*0.2;

	}.play;
}).play(AppClock);
)

// Frequenza nominale di oscillazione dei poli:
// theta = incremento angolare per breakpoint (radianti)
// dur = durata del breakpoint (secondi)
//
// Iterazioni per ciclo: N = 2*pi/theta
// Periodo: T = (2*pi/theta)*dur
// Frequenza: freq = theta/(2*pi*dur)
//
// Formula inversa: theta = 2*pi*freq*dur
// Frequenza di Nyquist dei breakpoint: 1/(2*dur)
