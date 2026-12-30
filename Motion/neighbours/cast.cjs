'use strict';
// Measurements in a 200-high cel. The engine supplies world height and pace.
// bounce, reach and trail govern gait. Bend is measured at the collar.
const cast={
  baker:{width:18,chin:59,head:1.06,bend:3,bounce:2.6,reach:12,trail:4,lift:9,
    top:'ivory',trim:'scarlet',bottom:'indigo',belt:'russet',boot:'umber',hair:'umber'},
  fruit:{width:14,chin:60,head:1.09,bend:3,bounce:3.3,reach:16,trail:8,lift:11,
    top:'jade',trim:'gold',bottom:'scarlet',belt:'gold',boot:'russet',hair:'russet',skirt:64},
  post:{width:15,chin:63,head:1.05,bend:6,bounce:3.5,reach:19,trail:7,lift:13,
    top:'scarlet',trim:'gold',bottom:'navy',belt:'umber',boot:'umber',hair:'raven'},
  fisher:{width:18,chin:58,head:1.09,bend:4,bounce:2.4,reach:13,trail:5,lift:9,
    top:'navy',trim:'jade',bottom:'pine',belt:'ivory',boot:'navy',hair:'silver'},
  elder:{width:16,chin:56,head:1.13,bend:7,bounce:1.7,reach:9,trail:3,lift:7,
    top:'plum',trim:'ivory',bottom:'lilac',belt:'moss',boot:'plum',hair:'silver',skirt:73},
  child:{width:15,chin:54,head:1.29,bend:4,bounce:4.7,reach:21,trail:10,lift:16,
    top:'gold',trim:'azure',bottom:'navy',belt:'russet',boot:'russet',hair:'umber'},
  merchant:{width:17,chin:60,head:1.07,bend:7,bounce:2.2,reach:12,trail:4,lift:8,
    top:'russet',trim:'gold',bottom:'plum',belt:'pine',boot:'umber',hair:'raven'},
  tea:{width:14,chin:61,head:1.06,bend:2,bounce:2.2,reach:11,trail:4,lift:8,
    top:'pine',trim:'lilac',bottom:'jade',belt:'scarlet',boot:'plum',hair:'raven',skirt:72},
};
for(const [key,role] of Object.entries(cast)) role.key=key;
module.exports=cast;
