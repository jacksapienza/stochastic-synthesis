// modello AR(1)
// coeffAR preserva una forte memoria del valore precedente a 0.99, 0.5 ha una memoria moderata,
// a 0 nessuna memoria (white noise)
// a -0.99	forte alternanza di segno
b = Buffer.alloc(s, 1, 1);
b.setn(0, [0]);
b.getn(0, 1, { |values| values.postln });

(
{

	var amp = Dbufrd(b, 0);
	// prova 0.99; 0; -0.99; 0.5;
	var coeffAR = 0.99;
	var innov = Dwhite(-0.1, 0.1, inf);
	var valAmp = (amp*coeffAR) + innov;
	var writeAmp = Dbufwr(valAmp, b);


	DemandEnvGen.ar(writeAmp, 0.001, shape: 1)*0.2;
}.play;
)