// modello AR(1)
// coeffAR preserva una forte memoria del valore precedente a 0.99, 0.5 ha una memoria moderata,
// a 0 nessuna memoria (white noise)
// a -0.99	forte alternanza di segno
b = Buffer.alloc(s, 1, 1);
b.setn(0, [0, 0.001]);
b.getn(0, 2, { |values| values.postln });


(
{
	var innov, innovDur, valAmp, valDur, writeAmp, writeDur;

	var amp = Dbufrd(b, 0);
	// prova 0.99; 0; -0.99; 0.5;
	var coeffAR = -0.99;
	innov = Dwhite(-0.1, 0.1, inf);
	valAmp = (amp*coeffAR) + innov;

	writeAmp = Dbufwr(valAmp, b, 0);



	DemandEnvGen.ar(writeAmp, 0.001, shape: 1)*0.2!2;
}.play;
)


// modello AR(1) con durate AR(1) ed esclusione delle durate negative
(
Routine({
	b = Buffer.alloc(s, 2, 1);
	s.sync;
	b.setn(0, [0, 0.001]);
	s.sync;
	"Buffer ready!".postln;
{
	var a, c, innov, innovDur, valAmp, valDur, writeAmp, writeDur;

	var amp = Dbufrd(b, 0);
	var dur = Dbufrd(b, 1);
	// prova 0.99; 0; -0.99; 0.5;
	var coeffAR = -0.99;
	var coeffARdur = -0.99;
	var mediaDur = 0.01;
	var devStd = 0.02; // 20 millisecondi
	var maxDevStd = ((mediaDur*(1 - coeffARdur.abs))/(3*(1-(coeffARdur.pow(2)))).sqrt);
        devStd = devStd.min(maxDevStd*0.99); // limitare devStd in base al massimo ammissibile
	a = ((3*(devStd.pow(2)))*(1-(coeffARdur.pow(2)))).sqrt;
	c = mediaDur*(1-coeffARdur);
	innov = Dwhite(-0.1, 0.1, inf);
	innovDur = Dwhite(a.neg, a, inf);
	valAmp = (amp*coeffAR) + innov;
	valDur = c + (dur*coeffARdur) + innovDur;

	writeAmp = Dbufwr(valAmp, b, 0);
	writeDur = Dbufwr(valDur, b, 1);


	DemandEnvGen.ar(writeAmp, writeDur, shape: 1)*0.7!2;
}.play;
}).play(AppClock);
)