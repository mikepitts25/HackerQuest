extends "res://scripts/nightline/shore/miniature.gd"
## The ferry, the archive and the train's two side stops.


func assemble(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"buoy","shed","telephone","lamps": _marina(k,a,b)
		"loaf","letter","buttons","snow": _bag(k,a,b)
		"compass","forks","moth","watch": _library(k,a,b)
		"disc","dance","buttons_gold","plane": _club(k,a,b)
		"helmet","moon","sunglasses","kite": _pier(k,a,b)


func mechanism(angle: float, wave: float, slow: float, step: float) -> void:
	match item:
		"watch":
			part.rotation.z = -angle
			hand.rotation.z = -angle/12.
		"buoy":
			part.rotation.z = .166*slow
			hand.position.x = wave*.146
		"telephone":
			part.rotation.z = .158*step if side<0 else -.329
			if side>=0: part.position.y += .146
			hand.rotation.z = .783*wave
		"lamps":
			part.position.y += .073*wave
			hand.position.y -= .044*slow
		"plane":
			shell.rotation = Vector3(.085*slow,.092*slow,.259*wave+.241)
			part.position.x = .068*step
			hand.position.x = .193*wave
		"moon","helmet":
			part.rotation.z = .072*wave
			hand.rotation.z = .318*wave
			hand.position.y += .091*slow


func _marina(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"buoy":
			k.pod(-UP*.286,Vector3(1.304,.439,1.097),RED)
			k.pod(-UP*.194,Vector3(1.257,.174,.991),CREAM)
			for s in [-1,1]:
				k.line(Vector3(s*.341,-.234,0),Vector3(s*.171,.433,0),.084,VERMILION)
			k.pod(UP*.387,Vector3(.581,.113,.568),NAVY)
			a.pod(UP*.512,Vector3(.281,.304,.294),trim,Vector3.ZERO,true)
			rim(k,-UP*.587,.414,.117,SKY,true,15,.058,3.051)
			for j in 2:
				var p := Vector3(.471+.187*j,.086+.126*j,0)
				b.pod(p,Vector3(.191,.116,.105),MILK,Vector3.ZERO,true)
				b.line(p+RIGHT*.061,p+Vector3(.061,.368,0),.04,CREAM,true)
			b.line(Vector3(.526,.455,0),Vector3(.716,.578,0),.058,MINT,true)
		"shed":
			Model.block(shell,-UP*.4,Vector3(1.694,.389,.643),JADE,.161)
			k.box(-UP*.272,Vector3(1.669,.083,.696),GOLD)
			k.box(Vector3(-.133,.029,0),Vector3(.81,.567,.561),BRASS)
			for s in [-1,1]:
				k.box(Vector3(-.133+s*.215,.377,0),Vector3(.588,.117,.721),RED,Vector3(0,0,-s*.511))
			k.box(Vector3(-.128,.058,.294),Vector3(.364,.291,.045),trim,Vector3.ZERO,true)
			for i in 2: k.box(Vector3(-.128,.058,.331),Vector3(.041,.363,.041),NAVY,Vector3(0,0,i*PI*.5))
			k.box(Vector3(.512,.014,0),Vector3(.207,.571,.219),STEEL)
			for j in 2: a.pod(Vector3(.517-.117*j,.469+.171*j,0),Vector3.ONE*(.188+.07*j),CREAM if j else SKY)
			for j in 3: b.pod(Vector3(-.688+j*.365,-.417,.384),Vector3.ONE*.121,CREAM)
		"telephone":
			Model.block(shell,Vector3(0,-.211,0),Vector3(1.311,.624,.641),VERMILION,.112)
			for s in [-1,1]:
				k.pod(Vector3(s*.379,.101,0),Vector3(.194,.389,.211),RED)
				a.pod(Vector3(s*.528,-.086,0),Vector3(.512,.392,.464),VERMILION)
				a.pod(Vector3(s*.532,-.197,0),Vector3(.434,.193,.42),GOLD)
			part.position = Vector3(0,.462,0)
			a.pod(Vector3.ZERO,Vector3(1.475,.279,.352),VERMILION)
			hand.position = Vector3(0,-.164,.357)
			disc(b,Vector3.ZERO,.338,CREAM)
			disc(b,FRONT*.042,.125,RED)
			for i in 10: b.pod(Vector3(.237*cos(PI*.2*i),.237*sin(PI*.2*i),.062),Vector3.ONE*.09,NAVY)
			k.line(Vector3(.413,.097,.238),Vector3(.571,-.384,.267),.067,trim)
		"lamps":
			for i in 3:
				var m := k if i==1 else (a if i==0 else b)
				var p := Vector3((i-1)*.471,0.,0.)
				m.box(p,Vector3(.384,.642,.338),JADE)
				m.box(p+UP*.337,Vector3(.437,.127,.442),BRASS)
				m.box(p-UP*.372,Vector3(.428,.149,.437),NAVY)
				m.pod(p+FRONT*.19,Vector3(.217,.46,.085),GRASS if side==-1 or i==side else trim,Vector3.ZERO,true)
				for s in [-1,1]: m.line(p+Vector3(s*.167,.367,0),p+UP*.639,.05,GOLD)


func _bag(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"loaf":
			k.pod(-UP*.12,Vector3(1.417,.837,.919),"e88138")
			for j in 3:
				k.pod(Vector3(-.339+j*.334,.077,.279),Vector3(.139,.531,.234),"ffcd79",Vector3(-.63,0,-.372))
				a.pod(Vector3(-.331+.271*j,.432,.0),Vector3(.068,.283,.08),MILK,Vector3(0,0,-.273))
			for j in 4: b.pod(Vector3(.574+.069*j,-.483+.044*(j%2),.101*j),Vector3.ONE*.103,GOLD)
		"letter":
			Model.block(shell,Vector3.ZERO,Vector3(1.399,.86,.132),"c52637",.059)
			for s in [-1,1]:
				k.line(Vector3(s*.674,.397,.073),Vector3(0,-.077,.073),.042,GOLD)
				k.line(Vector3(s*.662,-.404,.074),Vector3(.232,.139,.074)*Vector3(s,1.,1.),.026,"fa6239")
			triangle(Vector3(-.663,.423,.084),Vector3(.663,.423,.084),Vector3(0,-.071,.089),RED)
			finish(shell)
			part.position = Vector3(.009,-.071,.142)
			disc(a,Vector3.ZERO,.162,GOLD)
			a.pod(FRONT*.041,Vector3(.191,.148,.037),NAVY)
			b.box(Vector3(.457,.262,.111),Vector3(.213,.246,.046),MILK,Vector3(0,0,.138))
			b.pod(Vector3(.457,.262,.162),Vector3(.143,.136,.047),JADE)
		"buttons":
			button(k,Vector3(0,-.189,0),.394,RED)
			part.position = Vector3(-.414,.2,.17)
			hand.position = Vector3(.428,.203,.236)
			button(a,Vector3.ZERO,.314,trim)
			button(b,Vector3.ZERO,.348,SKY)
			k.line(Vector3(-.448,.252,.272),Vector3(.461,.236,.319),.028,CREAM)
		"snow":
			k.pod(Vector3(0,-.263,0),Vector3(.826,.732,.795),"c0f1ff")
			k.pod(UP*.229,Vector3(.69,.634,.616),CREAM)
			k.pod(UP*.07,Vector3(.731,.159,.765),RED)
			k.pod(UP*.491,Vector3(.712,.089,.641),INK)
			k.box(UP*.562,Vector3(.461,.354,.476),NAVY)
			k.box(UP*.561,Vector3(.491,.109,.493),trim)
			eyes(k,Vector3(0,.299,.282),.078,.129)
			k.pod(Vector3(.061,.24,.376),Vector3(.106,.092,.237),VERMILION,Vector3(0,.519,0))
			for i in 2:
				k.pod(Vector3(0,-.188-i*.187,.39),Vector3.ONE*.079,NAVY)
				var m := a if not i else b
				for j in 3: m.box(Vector3.ZERO,Vector3(.041,.252,.052),SKY,Vector3(0,0,j*PI/3.),true)
			part.position = Vector3(-.627,.328,.016)
			hand.position = Vector3(.611,-.099,0)


func _library(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"compass":
			for s in [-1,1]:
				var angle: float = .21*s
				var p := Vector3(s*.341,-.086,0)
				Model.block(shell,p,Vector3(.746,1.017,.17),JADE,.062,angle)
				k.box(p+FRONT*.112,Vector3(.675,.958,.097),MILK,Vector3(0,0,angle))
				for j in 3: k.box(p+Vector3(s*.058,.135-j*.196,.171),Vector3(.411,.061,.041),STEEL,Vector3(0,0,angle))
			hand.position = Vector3(.279,.178,.255)
			rim(b,Vector3.ZERO,.411,.06,GOLD,true)
			disc(b,Vector3.ZERO,.379,NAVY)
			triangle(UP*.339,Vector3(.119,0,0),Vector3(-.119,0,0),RED)
			triangle(-UP*.339,Vector3(.119,0,0),Vector3(-.119,0,0),CREAM)
			part.position = Vector3(.279,.178,.333)
			finish(part)
			a.pod(FRONT*.018,Vector3.ONE*.121,MINT,Vector3.ZERO,true)
		"forks":
			k.pod(-UP*.029,Vector3(1.186,.938,.801),RED)
			k.pod(UP*.139,Vector3(1.323,.211,.824),MILK)
			k.pod(UP*.182,Vector3(1.113,.142,.736),GOLD)
			k.pod(-UP*.46,Vector3(.526,.131,.341),MILK)
			for s in [-1,1]:
				k.pod(Vector3(s*.077,-.174,.392),Vector3(.202,.305,.088),MILK,Vector3(0,0,-s*.599),true)
				var m := a if s<0 else b
				m.line(-UP*.414,UP*.116,.065,SKY)
				m.box(UP*.133,Vector3(.204,.059,.067),CREAM)
				for i in 3: m.box(Vector3(.083*(i-1),.259,0),Vector3(.045,.222,.052),CREAM)
			part.position = Vector3(-.26,.339,-.212)
			hand.position = Vector3(.26,.339,-.212)
		"moth":
			k.pod(Vector3.ZERO,Vector3(.26,.873,.303),BRASS)
			k.pod(UP*.243,Vector3(.314,.287,.298),GOLD)
			eyes(k,Vector3(0,.248,.111),.108,.091)
			for s in [-1,1]:
				k.line(UP*.244,Vector3(s*.226,.6,0),.033,MILK)
				k.pod(Vector3(s*.222,.603,0),Vector3.ONE*.074,MINT,Vector3.ZERO,true)
			wings(a,b,.924,GOLD,LILAC)
			for j in 3:
				k.pod(Vector3(.0,-.331+j*.144,.072),Vector3(.183,.044,.127),NAVY)
		"watch":
			rim(k,UP*.535,.163,.061,GOLD,false,16)
			disc(k,Vector3.ZERO,.569,BRASS)
			disc(k,FRONT*.068,.498,MILK)
			for j in 12:
				var p := Vector3(.426*cos(PI*j/6.),.426*sin(PI*j/6.),.119)
				k.box(p,Vector3(.083,.047,.061),NAVY,Vector3(0,0,j*PI/6.))
			part.position = FRONT*.157
			hand.position = FRONT*.203
			a.line(Vector3.ZERO,UP*.363,.043,RED)
			b.line(Vector3.ZERO,Vector3(.273,.051,0),.066,INK)
			k.pod(FRONT*.238,Vector3.ONE*.128,JADE)


func _club(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"disc":
			disc(k,Vector3.ZERO,.658,"251447")
			for i in 5: rim(k,FRONT*.037,.298+.073*i,.023,"604ab2",false,32)
			disc(k,FRONT*.046,.255,PINK)
			part.position = Vector3(.004,0,.097)
			for s in [-1,1]: a.box(RIGHT*(.063*s),Vector3(.041,.296,.041),MILK,Vector3.ZERO,true)
			hand.position = Vector3(.518,.263,.093)
			disc(b,Vector3.ZERO,.219,GOLD)
			for s in [-1,1]: b.line(Vector3(.136*s,-.053,.066),Vector3(0,.074,.066),.064,NAVY)
		"dance":
			for s in [-1,1]:
				var x: float = .257*s
				var m := a if s<0 else b
				m.pod(Vector3(0,.29,0),Vector3(.241,.716,.227),PINK if s<0 else SKY)
				m.pod(Vector3(.081,-.137,.085),Vector3(.486,.293,.485),PINK if s<0 else SKY)
				m.box(Vector3(.081,-.209,.114),Vector3(.411,.071,.396),MILK,Vector3.ZERO,true)
				m.box(Vector3(0,.131,0),Vector3(.261,.082,.281),trim)
				for i in 3: k.pod(Vector3(x+.159*(i-1),-.426,0),Vector3.ONE*.105,MINT if (s+i)%2 else PINK,Vector3.ZERO,true)
			part.position.x = -.266
			hand.position.x = .266
		"buttons_gold":
			button(k,Vector3.ZERO,.489,GOLD)
			for j in 16:
				var angle := TAU*j/16.
				k.box(Vector3(.497*cos(angle),.497*sin(angle),0),Vector3(.136,.117,.148),GOLD if j%2 else BRASS,Vector3(0,0,angle))
			part.position = Vector3(-.531,.321,.129)
			hand.position = Vector3(.516,-.344,.133)
			for j in 2:
				a.box(Vector3.ZERO,Vector3(.066,.465,.064),MINT,Vector3(0,0,j*PI*.5),true)
				b.box(Vector3.ZERO,Vector3(.071,.376,.064),PINK,Vector3(0,0,j*PI*.5),true)
		"plane":
			var tip := Vector3(.941,.149,0)
			triangle(tip,Vector3(-.654,.093,.092),Vector3(-.569,-.326,0),LILAC)
			triangle(tip,Vector3(-.654,.093,-.092),Vector3(-.569,-.326,0),SKY)
			triangle(tip,Vector3(-.753,.498,-.613),Vector3(-.654,.093,-.092),CREAM)
			triangle(tip,Vector3(-.851,-.312,.593),Vector3(-.654,.093,.092),MILK)
			finish(shell)
			for i in 2:
				k.line(Vector3(-.53+i*.139,.333,-.359),Vector3(-.459+i*.139,.198,-.181),.032,NAVY)
				a.line(Vector3(-1.102,.378-.409*i,0),Vector3(-.846,.396-.411*i,0),.029,PINK,true)
			b.pod(Vector3(-.944,.226,0),Vector3(.283,.044,.046),trim,Vector3.ZERO,true)


func _pier(k: Kit, a: Kit, b: Kit) -> void:
	match item:
		"helmet":
			k.pod(-UP*.016,Vector3(1.054,.912,.95),VERMILION)
			k.pod(Vector3(0,-.243,.074),Vector3(1.281,.217,1.144),GOLD)
			k.box(UP*.133,Vector3(.155,.717,.721),GOLD)
			disc(k,Vector3(0,.067,.463),.201,NAVY)
			disc(k,Vector3(0,.067,.519),.147,CREAM,true)
			for i in 5:
				var p := Vector3((i-2)*.353,.578+.109*sin(2.57*i),.069)
				a.pod(p,Vector3.ONE*.121,trim,Vector3.ZERO,true)
				if i: a.line(p,p+Vector3(-.351,.109*(sin((i-1)*2.57)-sin(i*2.57)),0),.023,MILK)
			b.pod(Vector3(.583,.164,.361),Vector3(.229,.071,.056),MINT,Vector3.ZERO,true)
		"moon":
			k.pod(Vector3.ZERO,Vector3.ONE*1.118,"ffe199")
			for j in 6:
				var angle := j*2.393
				var r := .19+j*.048
				var p := Vector3(cos(angle)*r,sin(angle)*r,sqrt(.258-r*r))
				k.pod(p,Vector3.ONE*(.222-.014*j),"d89947")
			rim(a,Vector3.ZERO,.732,.019,SKY,true,26,.17,PI*1.549)
			hand.position = Vector3(.644,-.311,.123)
			for j in 2: b.box(Vector3.ZERO,Vector3(.062,.333,.04),trim,Vector3(0,0,j*PI*.5),true)
		"sunglasses":
			for s in [-1,1]:
				var p := Vector3(.413*s,0,0)
				k.line(p+RIGHT*.308*s,p+Vector3(.263*s,0,-.561),.072,GOLD)
				k.line(p,Vector3(0,.004,0),.073,trim)
				var m := a if s<0 else b
				rim(m,Vector3.ZERO,.336,.073,trim)
				disc(m,Vector3.ZERO,.319,RED if s<0 else "3255d4")
				for i in 2: m.box(Vector3(-.116+i*.093,.061,.061),Vector3(.041,.276,.039),PINK if s<0 else SKY,Vector3(0,0,-.49),true)
			part.position = LEFT*.414
			hand.position = RIGHT*.414
		"kite":
			part.position.y = .168
			for s in [-1,1]:
				var corner := Vector3(s*.492,0,0)
				triangle(UP*.473,corner,FRONT*.103,PINK if s<0 else GOLD)
				triangle(-UP*.573,corner,FRONT*.103,SKY if s<0 else LILAC)
				a.line(corner,FRONT*.114,.041,MILK)
			finish(part)
			a.line(-UP*.58,UP*.472,.032,GOLD)
			a.line(-UP*.574,Vector3(-.526,-.781,.035),.041,CREAM)
			bow(a,Vector3(-.462,-.761,.044),trim)
			for j in 3: b.pod(Vector3(.569+j*.053,.451-.415*j,.027),Vector3(.099,.199,.114),SKY,Vector3(0,0,-.524),true)
