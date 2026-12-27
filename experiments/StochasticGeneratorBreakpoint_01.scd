// incrementi stocastici e reinizializzazione periodica, terminazione per lunghezza:
({
	DemandEnvGen.ar(Dseq([Dseries(-1, Dwhite(0.01, 0.4, inf), Diwhite(4, 7, inf)), Dseries(1, Dwhite(-0.3, -0.03, inf), Diwhite(2, 8, inf))],inf),
		Dseq([Dseries(1, Diwhite(1, 4, inf), Diwhite(4, 7, inf)), Dseries(1, Diwhite(2, 5, inf), Diwhite(4, 9, inf))], inf)* SampleDur.ir, shape:1);
}.plot(0.01);
)


({
	DemandEnvGen.ar(Dseq([
		Dseries(-1, Dwhite(0.01, 0.3, inf), 25),
		Dseries(1, Dwhite(-0.01, -0.3, inf), 2)],
	inf),
	Dwhite(0.1, 0.3, inf)*SampleDur.ir, shape: 1);
}.plot(0.01);
)
// incrementi stocastici e reinizializzazione periodica, terminazione per soglia:

b = Buffer.alloc(s, 3, 1);
b.setn(0, [-1, 1, 0]);
b.getn(0, 3, { |values| values.postln });
(
{
	var switch, read, write, writeDir;
	var upper, lower, index;
	var writeTrig = Impulse.kr(10);
	var dir = Dbufrd(b, 1);
	var val = Dbufrd(b, 0) + (Dwhite(0.01, 0.3, inf)*dir);
	var valMem = Dbufwr(val, b, 2);
	var valRead = Dbufrd(b, 2);
	Demand.kr(writeTrig, 0, valMem);
	    upper = valRead >= 0.8;
	    lower = valRead <= -0.8;
	    index = (lower + (upper+1*upper));
	    switch = Dswitch1([dir, 1.0, -1.0], index);
	write = Dbufwr(valRead, b, 0);
	writeDir = Dbufwr(switch, b, 1);

	    Demand.kr(writeTrig, 0, writeDir);
	Demand.kr(writeTrig, 0, write).poll(writeTrig);
}.plot(1);
)

// incrementi stocastici e reinizializzazione periodica e interpolata, terminazione per soglia:
c = Buffer.alloc(s, 4, 1);
c.setn(0, [-1, 1, 0]);
c.getn(0, 3, { |values| values.postln });
(
{
	var dir = Dbufrd(c, 1);
	var amp = Dbufrd(c, 0);
	var upper = amp >= 0.8;
	var lower = amp <= -0.8;
	var index = (lower + (upper*2));
	var switch = Dswitch1([ dir, 1.0, -1.0], index);
	var writeDir = Dbufwr(switch, c, 1);
	var valAmp = amp + (Dwhite(0.1, 0.4, inf)*writeDir);
	var valDur = Dbrown(0.1, 4, 0.5, inf)*SampleDur.ir;
	var writeAmp = Dbufwr(valAmp, c, 0);

	DemandEnvGen.ar(writeAmp, valDur, shape: 1)*0.2;
}.plot(2);
)

// alternanza deterministica SGB:
(
{
	var dir = Dbufrd(c, 1);
	var amp = Dbufrd(c, 0);
	var upper = amp >= 0.8;
	var lower = amp <= -0.8;
	var index = (lower + (upper*2));
	var switch = Dswitch1([ dir, 1.0, -1.0], index);
	var writeDir = Dbufwr(switch, c, 1);
	// per rendere il suono meno rumoroso posso anche lavorare sulle ampiezze.
	// Riducendo la variazione stocastica del frammento
	var valAmp = amp + (Dwhite(0.12, 0.17, inf)*writeDir);
	var valDur = [
    Dbrown(20, 50, 4, inf),
    Dbrown(1, 3, 0.001, inf)
	] * SampleDur.ir;
	var durIndex = Diwhite(0, 1, inf);
	var switchDur = Dswitch1([ valDur[0], valDur[1]], Demand.kr(Impulse.kr(60), 0,
		Dseq([
			Dseries(0,0,Diwhite(3, 7, inf)),
			Dseries(1,0,Diwhite(1, 11, inf))
		], inf))
	);
	var writeAmp = Dbufwr(valAmp, c, 0);

	DemandEnvGen.ar(writeAmp, switchDur, shape: 1)*0.4!2;
}.play;
)



