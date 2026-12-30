'use strict';
const cast=require('../neighbours/cast.cjs');

// Keep gait, face and clothing independently selectable. A new hat should
// not also issue a dispatch satchel, a tray or the post carrier's stride.
const looks={};
function look(name,from,changes={}) {
  looks[name]={...cast[from],name,from,...changes};
}

// The gold jacket and blue scarf recur in the baker's apprentice's family.
// World height is a placement choice. The head-to-body ratio changes here.
look('child','child');
look('youth','child',{key:'youth',chin:60,head:1.14,bounce:3.8,lift:12,reach:18,
  trail:7,top:'azure',trim:'gold',face:'child'});
look('adult','post',{key:'adult',chin:62,bend:3,top:'navy',trim:'gold',bottom:'indigo',hair:'umber'});
look('successor','baker',{width:16,chin:62,bend:3,head:1.04,face:'child',trim:'azure',
  bounce:2.9,reach:15,lift:11});
look('elder','elder',{top:'indigo',belt:'gold',bottom:'pine',trim:'azure'});
look('retired','baker',{key:'retired',hair:'silver',top:'umber',trim:'scarlet',
  chin:55,bend:7,bounce:1.7,reach:10,lift:7,trail:3,head:1.09});

look('girl','child',{skirt:43,face:'fruit',top:'gold',trim:'jade',bottom:'scarlet',hair:'raven',head:1.21});
look('maiden','fruit',{top:'jade',trim:'gold',bottom:'azure',hair:'raven',skirt:57,chin:58,
  key:'tea',face:'fruit',head:1.13,bounce:3.8,reach:18,lift:13});
look('woman','tea',{top:'plum',trim:'ivory',bottom:'indigo',belt:'jade',skirt:71});
look('grandad','baker',{key:'grandad',hair:'silver',top:'pine',trim:'gold',bottom:'navy',
  chin:56,bend:8,bounce:1.5,reach:9,lift:7,trail:3,head:1.09});

look('father','post',{carrier:true,key:'father',hair:'russet',top:'indigo',bottom:'navy',
  trim:'gold',belt:'scarlet',bounce:1.8,bend:3,lift:8});
look('parent','fruit',{carrier:true,hair:'umber',top:'pine',trim:'gold',bottom:'plum',bounce:1.7,lift:8,bend:2});
look('bride','fruit',{key:'tea',face:'fruit',hair:'umber',top:'ivory',bottom:'ivory',trim:'scarlet',belt:'gold',skirt:76});
look('groom','post',{key:'groom',hair:'russet',bend:2,bounce:2.3,top:'indigo',trim:'ivory',
  belt:'scarlet',bottom:'navy',lift:9});

look('florist','fruit',{top:'lilac',bottom:'jade',trim:'moss',hair:'umber'});
look('carpenter','fisher',{face:'adult',hair:'umber',top:'pine',trim:'gold',bottom:'navy',belt:'russet'});
look('doctor','tea',{top:'ivory',bottom:'pine',trim:'jade',belt:'indigo',hair:'umber'});
look('teacher','post',{key:'teacher',hair:'russet',chin:61,head:1.06,bend:3,reach:13,bounce:2.5,
  top:'scarlet',trim:'gold',bottom:'indigo',belt:'navy'});
look('clockmaker','merchant',{top:'navy',trim:'gold',bottom:'moss',belt:'russet',hair:'umber'});
look('musician','fruit',{key:'tea',top:'indigo',bottom:'plum',trim:'gold',belt:'jade',
  hair:'raven',boot:'plum',skirt:68});
module.exports=looks;
