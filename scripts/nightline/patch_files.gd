extends RefCounted
## Repair files in Train Nine's fictional memory. Each job supplies the data
## the player sees, never a winning sequence. Desk files rotate after sleep.
## A marked command always adds one alarm. Spare slots can make a longer,
## unmarked program fit. All positions are one-based in the player interface.
const FILES := {
	"plaza": {
		"file":"ticket.buf", "from":["#7#9"], "voice":"MARA", "fare":"FARE", "limit":2,
		"write":["M..A",".RA.","F..E",".AR."],
	},
	"market": {
		"file":"lantern.bin", "from":["00001"], "voice":"10101", "fare":"01110", "limit":2,
		"flip":["345","124","3","2","145","15"],
	},
	"underpass": {
		"file":"pulse.buf", "from":["AERHT"], "voice":"HEART", "fare":"EARTH", "limit":3,
		"move":["35",">","15","23","14","45"],
	},
	"corp_row": {
		"file":"registry.log", "from":["X#X0#"], "voice":"ALIVE", "fare":"FILED", "limit":3,
		"write":["AL.5.","..X.D","..I..","F..E.","...VE",".IL.."],
	},
	"darknet": {
		"file":"loop.bin", "from":["000010"], "voice":"110011", "fare":"001101", "limit":4,
		"flip":["23","13","245","34","456","25"], "alarm":2,
	},
	"drowned_quarter": {
		"file":"doors.buf", "from":["CEERSU"], "voice":"RESCUE", "fare":"SECURE", "limit":4,
		"move":["23",">","16","13","46","36"], "alarm":0,
	},
	"parking_meter_node": {
		"file":"meter.bin", "from":["0001","0100","1011","1110"], "voice":"1001", "fare":"0011", "limit":2,
		"flip":["12","23","4","123"],
		"job":"The meter thinks every bay is full. Patch its occupancy flags.",
	},
	"coffee_shop_router": {
		"file":"order.buf", "from":["#A0#","00T#","7###","E09T"], "voice":"BREW", "fare":"TIPS", "limit":2,
		"write":["B.E.",".I.S",".R.W","T.P."],
		"job":"Yesterday’s orders are printing again. Fix the queue before the morning rush.",
	},
	"old_nas_box": {
		"file":"attic.idx", "from":["TBOK","KBTO","KTOB","BKOT"], "voice":"BOOK", "fare":"BOOT", "limit":3,
		"move":["c31","34","14","23","c23","12"], "alarm":0,
		"rule":"COPY overwrites the second slot with the first. SWAP trades two slots.",
		"job":"The old drive lost half its index. You’ll have to make two Os from one.",
	},
	"smart_billboard": {
		"file":"neon.bin", "from":["01010","01111","01100","11001"], "voice":"10110", "fare":"01101", "limit":3,
		"flip":["15","235","23","35","1","145"], "alarm":0,
		"job":"A dead frame keeps swallowing the last ad. Change which light banks fire.",
	},
	"crypto_kiosk": {
		"file":"till.buf", "from":["ALRTE","LTREA","RLETA","TAREL"], "voice":"LATER", "fare":"ALERT", "limit":3,
		"move":["34","15","45","13","12",">"], "alarm":0,
		"job":"The kiosk plays its closing chime every second. Rebuild the timer label.",
	},
	"corp_mail_relay": {
		"file":"outbox.buf", "from":["ISTNEL","SITNEL","SLINET"], "voice":"SILENT", "fare":"LISTEN", "limit":3,
		"move":["45","13","23","46","36",">"], "alarm":0,
		"job":"The mailroom has a voice message stuck in the queue. Restore its playback tag.",
	},
	"city_power_grid": {
		"file":"lamps.bin", "from":["011001","011111","101011","101101"], "voice":"101001", "fare":"011011", "limit":3,
		"flip":["246","45","26","456","146","24"], "alarm":0,
		"job":"The street lamps have lost their night pattern. Rebuild it on the test panel.",
	},
	"bank_core": {
		"file":"ledger.buf", "from":["ICRDET","IDECRT","IRETDC","RIECDT"], "voice":"DIRECT", "fare":"CREDIT", "limit":4,
		"move":["45","25","15","23",">","56"], "alarm":0,
		"job":"A dozen receipts point to the wrong teller. Fix their sorting label.",
	},
	"satellite_uplink": {
		"file":"orbit.seq", "from":["HRNTO","RNHTO","RONTH","TRHNO"], "voice":"NORTH", "fare":"THORN", "limit":4,
		"move":["45","24","35",">","<","25"], "alarm":0,
		"job":"The ferry tracker just lost its bearings. Restore the beacon’s call sign.",
	},
	"darknet_market": {
		"file":"stall.bin", "from":["010110","111101"], "voice":"111000", "fare":"010011", "limit":4,
		"flip":["35","134","6","15","456","346"], "alarm":0,
		"job":"Six market stalls share a broken sign. Reassign the flickering displays.",
	},
	"ai_datacenter": {
		"file":"echo.img", "from":["EC#LAR","RA#LCE"], "voice":"RECALL", "fare":"CALLER", "limit":4,
		"move":["56","16","35",">","~","c43"], "alarm":1,
		"rule":"COPY fills 3 from 4. SWAP trades slots. SHIFT wraps. REVERSE reads backwards.",
		"job":"The backup still hears the night of the flood. Recover its damaged voice tag.",
	},
	"motherlode_vault": {
		"file":"city.arc", "from":["M#ETRS","S#TERM","#ETRSM","S#MERT"], "voice":"STREAM", "fare":"MASTER", "limit":4,
		"move":["36","23","35","~",">",".A...."], "alarm":2,
		"rule":"WRITE fills slot 2. SWAP trades slots. SHIFT wraps. REVERSE reads backwards.",
		"job":"Your four city fragments woke the archive. Rebuild the last line of its index.",
	},
}
