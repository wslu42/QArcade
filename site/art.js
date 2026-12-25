// Original low-resolution illustrations. All scenes stay still during play.
function illustrate(canvas,scene){
  const c=canvas.getContext('2d'), w=canvas.width,h=canvas.height
  const box=(x,y,a,b,color)=>{c.fillStyle=color;c.fillRect(Math.floor(x),Math.floor(y),a,b)}
  const mint='#57ffd0', gold='#ffda71', pink='#ff507f', white='#fff6db'
  function sprite(x,y,rows,colors,scale=1){
    rows.forEach((row,j)=>[...row].forEach((n,i)=>{
      if(+n) box(x+i*scale,y+j*scale,scale,scale,colors[n-1])
    }))
  }
  const hero=scene==='sky', orchard=scene==='orchard'
  const gradient=c.createLinearGradient(0,0,0,h)
  gradient.addColorStop(0,orchard?'#176f85':'#19163c')
  gradient.addColorStop(1,hero?'#e14877':orchard?'#82e9bc':scene==='pong'?'#81375f':'#3f3792')
  c.fillStyle=gradient;c.fillRect(0,0,w,h)
  for(let i=1;i<w;i++){
    const x=(i*71)%w,y=Math.floor((1+Math.sin(i*i))*h*.49)
    box(x,y,1,1,i%3?'#ffffff69':white)
    if(i%23===0){box(x-1,y,3,1,white);box(x,y-1,1,3,white)}
  }
  if(hero){
    for(let i=-44;i<=44;i++){
      const radius=Math.floor(Math.sqrt(44*44-i*i))
      if(i<0||i%6>0)box(283-radius,73+i,2*radius,1,i<-17?gold:i<0?'#ffac60':i<18?'#ff784f':pink)
    }
    for(let j=0;j<3;j++)for(let x=0;x<w;x+=2){
      const y=100+j*17+Math.floor(12*Math.sin(x*.07+j*3)+5*Math.cos(x*.17)+3*Math.sin(x*.29))
      box(x,y,2,h,['#773562','#452354','#201638'][j])
      box(x,y,2,1,['#ef627c','#ad4573','#572762'][j])
    }
    const enemy=['001111100','012222210','122333221','123232321','122333221','013111310','031000130']
    for(const [x,y,end] of [[222,25,329],[251,54,308],[199,78,220],[339,87,0]]){
      if(end){box(x+7,y+4,end-x,4,'#00de7c');box(x+7,y+7,end-x,2,gold)}
      for(const i of end?[x,end]:[x])sprite(i,y,enemy,['#00634e','#00ed88',gold],2)
    }
    for(const x of [260,317]){
      box(x-2,65,5,56,'#ff4579');box(x-1,65,3,56,'#ffad69');box(x,65,1,56,white)
      for(let i=0;i<12;i++)box(x+Math.cos(i*5)*12,62+Math.sin(i*5)*11,2,2,white)
    }
    sprite(273,99,['00000100000','00001210000','00012221000','00012321000','01013331010','01113331110','12221112221','13311111331','11004440011','00004540000','00000500000'],['#762155',pink,white,'#ff773e',gold],3)
  }else if(orchard){
    box(0,47,w,20,'#277356')
    for(const x of [10,64,119]){
      box(x+12,31,5,23,'#7e3e39')
      sprite(x,10,['0001111000','0112222110','0122222221','1223322321','1222222221','1122223221','0111111110'],['#005843','#0cd672','#ff395c'],3)
    }
    for(let i=0;i<40;i++)box(i*13%w,50+i*7%13,2,2,gold)
  }else if(scene==='farmSky'){
    for(let x=0;x<w;x++){
      const y=22+7*Math.sin(x/23)+4*Math.cos(x/12)
      box(x,y-9,1,12,'#305979')
      box(x,y-4,1,6,'#258c99')
      box(x,y,1,2,mint)
      box(x,101+4*Math.sin(x/7),1,50,'#101733')
    }
    for(let i=-29;i<=29;i++){
      const r=Math.round(Math.sqrt(841-i*i))
      box(284-r,55+i,r*2,1,i<-13?'#ffa773':i<0?'#f77989':'#af559b')
    }
    for(let i=-48;i<=48;i++)box(284+i,56-i/4,1,2,gold)
    for(const [x,n,col] of [[234,39,white],[334,39,white],[284,64,gold]]){
      box(x-22,112,44,6,'#253a5f')
      box(x-15,112,30,2,mint)
      for(let i=0;i<n;i++){
        const dx=10*Math.sin(i/5)
        if(x===284){
          if(i%5===0)box(x-Math.abs(dx),111-i,2*Math.round(Math.abs(dx)),1,'#ff934f')
          box(x-dx-2,110-i,4,2,'#ff934f')
        }
        box(x+dx-2,110-i,4,2,col)
      }
      sprite(x-15,95-n,['00000100000','01001210010','01201210210','00122222100','00023232000','11223332211','00023232000','00122222100','01201210210','01001210010','00000100000'],[col,x===284?'#ff934f':'#54d9de',white],3)
    }
    for(let i=0;i<100;i++){
      const x=234+i,y=61+5*Math.sin(i/5)
      box(x,y,1,2,white)
      box(x,122-y,1,1,mint)
    }
  }else if(scene==='farmer'){
    for(let i=0;i<160;i++)box(i,9+4*Math.sin(i/13),1,2,mint)
    for(const x of [28,80,132]){
      box(x-19,54,38,4,'#203956')
      box(x-10,54,20,2,mint)
      for(let i=0;i<32;i++){
        const y=53-i,dx=8*Math.sin(i/4)
        box(x+dx,y,3,2,x===80?gold:white)
        if(x===80)box(x-dx,y,3,2,'#ffaa47')
      }
      sprite(x-4,14,['00100','01110','11211','01110','00100'],[x===80?gold:white,'#19163c'],2)
    }
  }else if(scene==='photon'){
    for(let j=0;j<6;j++){
      for(let x=0;x<w;x++)box(x,12+j*8+6*Math.sin(x/22),1,2,j===2?mint:'#8376ef')
      box(88+j*9,12+j*8+6*Math.sin((88+j*9)/22)-1,4,4,j%2?pink:gold)
    }
    for(let i=0;i<4;i++)box(25+i*9,30,7,3,mint)
    box(60,26,10,10,mint);box(62,28,6,6,white)
  }else{
    for(let i=0;i<h;i+=7)box(79,i,2,4,'#ffffff68')
    box(23,11,5,24,mint);box(132,32,5,24,pink)
    for(let i=0;i<6;i++)box(53+i*8,14+i*4,6,6,i===5?white:'#ff9f79')
  }
}
