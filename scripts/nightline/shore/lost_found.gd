extends "res://scripts/nightline/shore/miniature.gd"
## Street windows in railway order. Names follow the four cards in each
## neighbour's deck. All moving parts share a local forward direction.


func assemble(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"suitcase","umbrella","glove","bench": _luggage(k,a,b)
		"prawn","jar","pear","brush": _atelier(k,a,b)
		"biscuit","bat","bird","seal": _vet(k,a,b)
		"lift","ring","ink","paper": _news(k,a,b)
		"boots","cats","popcorn","pencils": _cinema(k,a,b)


func mechanism(_angle: float, wave: float, slow: float, step: float) -> void:
	match item:
		"umbrella":
			part.rotation.y = slow*1.133
			hand.rotation.z = wave*.176
		"jar":
			part.position.y += .083*wave
			part.position.x += .173*slow
			hand.position.x = -.266*slow
		"lift":
			part.position.y += .283*wave
			hand.position.y -= .317*slow
		"seal":
			part.rotation.z = step*.123
			hand.position += Vector3(.121*wave,.049*slow,0)


func _luggage(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"suitcase":
			Model.block(shell,Vector3.ZERO,Vector3(1.34,.895,.544),RED,.138)
			Model.block(shell,Vector3(0,.485,0),Vector3(.456,.226,.139),BRASS,.058)
			for s in [-1,1]:
				k.box(Vector3(s*.451,0,0),Vector3(.121,.904,.558),trim)
				for t in [-1,1]: k.pod(Vector3(s*.45,t*.304,.286),Vector3.ONE*.079,INK)
			part.position = Vector3(-.418,-.486,.148)
			hand.position = Vector3(.418,-.486,.148)
			wheel(a,Vector3.ZERO,.169)
			wheel(b,Vector3.ZERO,.169)
			k.box(Vector3(.099,.047,.296),Vector3(.45,.254,.037),CREAM,Vector3(0,0,-.183))
			k.box(Vector3(.051,.056,.321),Vector3(.214,.056,.02),NAVY,Vector3(0,0,-.183))
		"umbrella":
			k.line(Vector3(0,-.533,0),Vector3(0,.723,0),.056,GOLD)
			rim(k,Vector3(-.122,-.539,0),.124,.069,PINK,false,12,PI,PI)
			part.position.y = .158
			for i in 12:
				var p := Vector3(.816*cos(i*PI/6.),0,.816*sin(i*PI/6.))
				var q := Vector3(.816*cos((i+1)*PI/6.),0,.816*sin((i+1)*PI/6.))
				var c := PINK if i%2 else RED
				triangle(UP*.481,p*.61+UP*.283,q*.61+UP*.283,c)
				panel(p*.61+UP*.283,p,q,q*.61+UP*.283,c)
				a.line(p,q,.038,CREAM,true)
				a.line(UP*.489,p*.61+UP*.286,.022,MILK)
				a.pod(p-UP*.046,Vector3.ONE*.089,trim,Vector3.ZERO,true)
			finish(part)
			hand.position = Vector3(.433,-.339,.17)
			b.pod(Vector3.ZERO,Vector3(.441,.35,.383),MINT)
			b.pod(UP*.133,Vector3(.381,.048,.329),"682836")
			rim(b,Vector3(.206,0,0),.119,.053,MILK,false,14)
		"glove":
			for s in [-1,1]:
				var m := a if s==-1 else b
				m.pod(UP*.048,Vector3(.529,.873,.464),SKY)
				m.pod(Vector3(-.237,-.021,.102),Vector3(.242,.417,.235),SKY,Vector3(0,0,.371))
				m.box(-UP*.417,Vector3(.568,.229,.421),CREAM)
				for i in 3: m.box(Vector3((i-1)*.134,-.427,.218),Vector3(.059,.127,.019),PINK)
				for j in 3: m.box(Vector3(0,.081,.224),Vector3(.045,.263,.026),MILK,Vector3(0,0,j*PI/3.))
			part.position.x = -.395
			hand.position.x = .395
		"bench":
			for i in 3:
				k.box(Vector3(0,-.167,.17*i),Vector3(1.635,.089,.159),BRASS)
				k.box(Vector3(0,.023+i*.172,-.071),Vector3(1.635,.139,.084),"de7534")
			for s in [-1,1]:
				k.line(Vector3(s*.593,-.521,.129),Vector3(s*.593,.423,-.118),.124,JADE)
				k.line(Vector3(s*.593,-.155,.24),Vector3(s*.593,-.533,.41),.109,NAVY)
				rim(k,Vector3(s*.771,-.145,.192),.189,.071,trim,false,12,0.,PI)
			part.position = Vector3(.295,-.046,.28)
			a.pod(Vector3.ZERO,Vector3(.622,.116,.45),NAVY)
			a.pod(UP*.088,Vector3(.413,.31,.327),JADE)
			a.pod(UP*.054,Vector3(.458,.082,.354),GOLD)
			for s in [-1,1]: b.pod(Vector3(-.31+s*.067,.591,.05),Vector3(.175,.282,.076),PINK,Vector3(0,0,-s*.527),true)


func _atelier(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"prawn":
			for i in 7:
				var angle := .37+i*.573
				var p := Vector3(.455*cos(angle),.435*sin(angle),0)
				var d := .524-i*.034
				k.pod(p,Vector3(d,d,d),VERMILION if i%2==0 else PINK)
				rim(k,p, .37*d,.041,CREAM,false,10,angle-.831,1.66)
			hand.position = Vector3(-.21,-.403,0)
			for s in [-1,1]: b.pod(Vector3(.162,.091*s,0),Vector3(.421,.168,.247),RED,Vector3(0,0,.514*s))
			part.position = Vector3(.398,.119,.052)
			a.pod(Vector3.ZERO,Vector3(.682,.651,.58),VERMILION)
			eyes(a,Vector3(.04,.04,.274),.115,.143)
			for i in 3: a.box(Vector3(-.05+i*.086,-.089,.271),Vector3(.084,.071,.061),CREAM)
			for s in [-1,1]: a.line(UP*.203,Vector3(.321*s,.59,.071),.031,trim,true)
		"jar":
			k.pod(Vector3.ZERO,Vector3(.961,1.132,.897),JADE)
			k.pod(Vector3(0,-.077,.183),Vector3(.938,.842,.689),"3ab8f1")
			for y in [-.512,.461,.543]: k.pod(UP*y,Vector3(.811,.158,.757),CREAM if y<0 else BRASS)
			k.line(Vector3(-.372,-.154,.334),Vector3(-.372,.198,.336),.047,MINT,true)
			b.pod(Vector3(0,.192,.498),Vector3(.34,.113,.09),CREAM,Vector3.ZERO,true)
			part.position = Vector3(0,-.095,.546)
			a.pod(Vector3.ZERO,Vector3(.404,.226,.155),GOLD)
			a.pod(LEFT*.195,Vector3(.133,.29,.097),VERMILION)
			a.pod(Vector3(.117,.023,.067),Vector3.ONE*.065,NAVY)
			for j in 3: b.pod(Vector3(.239,.139+j*.147,.479),Vector3.ONE*.063,MINT,Vector3.ZERO,true)
		"pear":
			k.pod(-UP*.159,Vector3(.911,.821,.851),GRASS)
			k.pod(UP*.148,Vector3(.641,.838,.644),"cde046")
			k.line(UP*.333,Vector3(-.11,.734,0),.084,BRASS)
			a.pod(Vector3(.147,.56,.056),Vector3(.517,.217,.132),JADE,Vector3(0,0,.58))
			hand.position = Vector3(-.427,-.377,.398)
			b.pod(Vector3.ZERO,Vector3(.589,.196,.231),MILK)
			disc(b,UP*.131,.183,VERMILION)
			for j in range(1,19):
				var r := .134*j/18.
				var p := UP*.13+FRONT*.046
				b.line(p+Vector3(cos(j*.55),sin(j*.55),0)*r,p+Vector3(cos((j-1)*.55),sin((j-1)*.55),0)*r,.025,CREAM)
			b.line(LEFT*.191,Vector3(-.26,.163,.029),.043,MILK)
			b.pod(Vector3(-.26,.177,.029),Vector3.ONE*.076,NAVY)
		"brush":
			k.pod(-UP*.132,Vector3(1.234,.853,.228),MILK,Vector3(0,0,.196))
			for j in 5:
				k.pod(Vector3(-.374+j*.19,-.258-.14*sin(j*PI*.25),.118),Vector3(.174,.159,.079),[PINK,JADE,GRASS,SKY,VERMILION][j])
			for s in [-1,1]:
				var m := a if s<0 else b
				m.pod(Vector3.ZERO,Vector3(.126,.93,.12),NAVY)
				m.box(UP*.223,Vector3(.194,.244,.139),GOLD)
				m.pod(UP*.507,Vector3(.207,.37,.179),PINK if s<0 else SKY)
			part.position = Vector3(-.23,-.032,.201)
			hand.position = Vector3(.23,-.032,.201)


func _vet(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"biscuit":
			k.pod(-UP*.044,Vector3(.961,.879,.777),MILK)
			k.pod(Vector3(-.174,.044,.293),Vector3(.393,.416,.18),BRASS)
			k.pod(Vector3(0,-.224,.366),Vector3(.557,.374,.274),CREAM)
			eyes(k,Vector3(0,.039,.384),.136,.178)
			k.pod(Vector3(0,-.154,.524),Vector3(.164,.126,.115),NAVY)
			b.pod(Vector3(.057,-.392,.467),Vector3(.149,.251,.066),PINK)
			for s in [-1,1]:
				a.pod(Vector3(s*.493,.061,.041),Vector3(.366,.748,.267),BRASS,Vector3(0,0,s*.389))
				k.pod(Vector3(s*.232,-.439,.164),Vector3(.286,.237,.274),MILK)
			bow(k,Vector3(.563,.265,.255),RED)
		"bat":
			rim(k,UP*.681,.216,.062,SKY,false,18,PI,PI)
			for s in [-1,1]: k.line(Vector3(s*.217,.669,0),Vector3(s*.218,.816,.044),.053,NAVY)
			for s in [-1,1]: k.line(Vector3(s*.088,.251,0),Vector3(s*.084,.52,.021),.061,trim)
			k.pod(Vector3.ZERO,Vector3(.488,.788,.49),"694697")
			k.pod(-UP*.247,Vector3(.612,.438,.484),NAVY)
			eyes(k,Vector3(0,-.226,.229),.131,.134,trim)
			for s in [-1,1]:
				k.pod(Vector3(s*.208,-.452,.04),Vector3(.182,.339,.146),LILAC,Vector3(0,0,s*.248))
				k.box(Vector3(s*.077,-.391,.195),Vector3(.056,.118,.053),MILK)
			wings(a,b,.946,LILAC,"805fc8")
		"bird":
			k.pod(Vector3(0,-.148,0),Vector3(.693,.785,.698),"959bbe")
			k.pod(Vector3(0,-.068,.208),Vector3(.563,.54,.442),JADE)
			k.pod(Vector3(.042,.291,.102),Vector3(.622,.559,.581),STEEL)
			eyes(k,Vector3(.04,.31,.327),.136,.17,GOLD)
			k.pod(Vector3(.071,.206,.435),Vector3(.135,.107,.232),VERMILION)
			for s in [-1,1]: k.pod(Vector3(s*.164,-.519,.142),Vector3(.149,.121,.377),VERMILION)
			wings(a,b,.81,NAVY,"91bcdb")
			a.box(Vector3(-.277,.027,.169),Vector3(.256,.404,.058),MILK,Vector3(0,0,-.362))
		"seal":
			k.pod(Vector3(-.18,-.286,0),Vector3(1.09,.508,.635),"98b9d1",Vector3(0,0,.189))
			k.pod(Vector3(.115,-.186,.218),Vector3(.576,.528,.356),CREAM)
			for s in [-1,1]:
				k.pod(Vector3(-.68,-.189,.127*s),Vector3(.257,.484,.194),STEEL,Vector3(s*.41,0,.976))
				k.pod(Vector3(.145+s*.293,-.263,.283),Vector3(.226,.511,.155),STEEL,Vector3(0,0,s*.462))
			part.position = Vector3(.151,.181,.036)
			a.pod(Vector3.ZERO,Vector3(.769,.729,.646),"afc9df")
			eyes(a,Vector3(.033,.062,.293),.131,.18)
			for s in [-1,1]: a.pod(Vector3(.058+s*.104,-.041,.366),Vector3(.255,.213,.178),CREAM)
			a.pod(Vector3(.058,.034,.467),Vector3(.146,.093,.083),NAVY)
			hand.position = Vector3(.672,.339,.137)
			for i in 2: b.line(Vector3(.101*i,.081*i,0),Vector3(.15+.119*i,.12+.113*i,0),.04,trim,true)


func _news(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"lift":
			Model.block(shell,Vector3.ZERO,Vector3(1.214,1.31,.456),STEEL,.096)
			for s in [-1,1]:
				var m := a if s<0 else b
				var x: float = .272*s
				k.box(Vector3(x,0,.238),Vector3(.468,1.16,.06),INK)
				m.box(Vector3(x,0,.279),Vector3(.428,.457,.109),RED if s<0 else JADE)
				m.box(Vector3(x,.037,.337),Vector3(.334,.251,.033),trim,Vector3.ZERO,true)
				m.pod(Vector3(x,.067,.369),Vector3.ONE*.157,BRASS)
				m.pod(Vector3(x,-.047,.368),Vector3(.257,.138,.043),NAVY)
				m.line(Vector3(x+.097,-.037,.366),Vector3(x+.174,.098,.37),.061,MILK)
		"ring":
			Model.block(shell,-UP*.29,Vector3(.934,.377,.72),PINK,.109)
			Model.block(shell,Vector3(0,.145,-.393),Vector3(.921,.834,.203),RED,.083)
			k.box(Vector3(0,.143,-.283),Vector3(.753,.69,.041),NAVY)
			rim(k,Vector3(0,.028,.026),.267,.067,GOLD,true)
			k.pod(Vector3(.0,.326,.065),Vector3(.354,.298,.277),MINT,Vector3(0,0,PI*.25),true)
			part.position = Vector3(.544,.344,0)
			hand.position = Vector3(-.534,.497,0)
			for i in 2:
				a.box(Vector3.ZERO,Vector3(.062,.412,.048),MILK,Vector3(0,0,i*PI*.5),true)
				b.box(Vector3.ZERO,Vector3(.043,.229,.046),trim,Vector3(0,0,i*PI*.5),true)
		"ink":
			Model.block(shell,Vector3(-.13,-.212,0),Vector3(.811,.712,.651),"433292",.163)
			for y in [.161,.254]: k.pod(Vector3(-.13,y,0),Vector3(.534,.116,.52),trim)
			k.box(Vector3(-.13,-.26,.352),Vector3(.522,.304,.072),CREAM)
			part.position = Vector3(-.13,-.26,.408)
			a.box(Vector3.ZERO,Vector3(.156,.148,.029),JADE,Vector3(0,0,PI*.25))
			k.line(Vector3(-.13,.221,.038),Vector3(.617,.757,.052),.049,NAVY)
			for i in 7: k.pod(Vector3(.124+.051*i,.437+.038*i,.056),Vector3(.184,.265,.084),SKY if i%2 else LILAC,Vector3(0,0,.791))
			for j in 3: b.pod(Vector3(.424+.126*j,-.53,.1*j),Vector3(.17,.067,.203),"664fc9")
		"paper":
			for j in 2:
				k.box(Vector3(.073*j,.087*j,-.052*j),Vector3(1.104,.879,.05),CREAM if not j else "95bdd5",Vector3(0,0,-.14*j))
			k.box(Vector3(0,.289,.036),Vector3(.957,.172,.042),NAVY)
			k.box(Vector3(.212,-.113,.036),Vector3(.501,.472,.045),SKY)
			for j in 6: k.box(Vector3(-.284,.131-.096*j,.043),Vector3(.348,.044,.051),STEEL)
			part.position = Vector3(.461,-.237,.142)
			disc(a,Vector3.ZERO,.307,RED)
			for s in [-1,1]: a.box(FRONT*.072,Vector3(.067,.443,.051),MILK,Vector3(0,0,s*PI*.25),true)
			bow(b,Vector3(-.453,.411,.13),trim)


func _cinema(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"boots":
			for s in [-1,1]:
				var m := a if s<0 else b
				m.pod(-UP*.286,Vector3(.548,.461,.839),PINK)
				m.box(Vector3(.0,-.483,.039),Vector3(.527,.079,.724),NAVY)
				m.box(Vector3(.0,.118,-.107),Vector3(.428,.722,.463),RED)
				for i in 3: m.box(Vector3(0,.202-.134*i,.143),Vector3(.296,.046,.039),GOLD)
				for j in 10: m.pod(Vector3(cos(j*PI*.2)*.223,.43,.239*sin(j*PI*.2)-.102),Vector3.ONE*.225,MILK)
			part.position.x = -.386
			hand.position.x = .386
		"cats":
			k.box(-UP*.297,Vector3(1.411,.523,.727),BRASS)
			k.box(Vector3(0,-.265,.384),Vector3(1.426,.073,.041),GOLD)
			var cats := [a,b]
			for i in 2:
				var m: Kit = cats[i]
				var shade := VERMILION if not i else "2c354e"
				m.pod(Vector3.ZERO,Vector3(.66,.62,.571),shade)
				for s in [-1,1]:
					m.pod(Vector3(.211*s,.215,0),Vector3(.209,.338,.22),shade,Vector3(0,0,-.262*s))
					m.pod(Vector3(.223*s,.258,.081),Vector3(.082,.154,.103),PINK)
					m.pod(Vector3(.15*s,-.203,.304),Vector3(.19,.178,.194),MILK)
				eyes(m,Vector3(0,.049,.26),.125,.132,NAVY if not i else MINT)
				m.pod(Vector3(0,-.039,.306),Vector3(.08,.063,.068),PINK)
			part.position = Vector3(-.338,.166,.14)
			hand.position = Vector3(.337,.129,.135)
		"popcorn":
			for i in 16:
				var angle := i*TAU/16.
				k.box(Vector3(.413*sin(angle),-.164,.413*cos(angle)),Vector3(.176,.797,.055),CREAM if i%2 else RED,Vector3(.106,angle,0))
			for j in 26:
				var r := sqrt(j/26.)*.45
				k.pod(Vector3(r*sin(j*2.39),.447-.417*r,r*cos(j*2.39)),Vector3.ONE*.233,CREAM if j%3 else GOLD)
			a.pod(Vector3(-.206,.622,0),Vector3.ONE*.189,trim)
			b.pod(Vector3(.369,.512,.041),Vector3.ONE*.188,MILK)
			disc(k,Vector3(0,-.183,.471),.206,"8b185e")
			bow(k,Vector3(0,-.187,.521),PINK)
		"pencils":
			Model.block(shell,Vector3.ZERO,Vector3(.77,1.094,.324),JADE,.074)
			k.box(FRONT*.184,Vector3(.662,.936,.063),CREAM)
			for i in 4:
				k.box(Vector3(0,-.284+i*.119,.218),Vector3(.513,.037,.019),STEEL)
				rim(k,Vector3(-.27+.18*i,.492,0),.132,.033,trim,false,12)
			bow(k,Vector3(0,.201,.232),PINK)
			for i in [a,b]:
				i.box(Vector3.ZERO,Vector3(.124,1.,.139),GOLD if i==a else PINK)
				i.pod(UP*.427,Vector3(.136,.316,.134),MILK)
				i.pod(UP*.574,Vector3(.069,.076,.081),INK)
			part.position.x = -.566
			hand.position.x = .566
