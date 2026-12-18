const fs=require('fs'),path=require('path'),{spawn}=require('child_process')
const root=path.resolve(__dirname,'..')
const source=root+'/builds/poc-v0.0.3/movie/'
const out=root+'/docs/art/validation/poc-v0.0.3/motion.webm'
const encoder=spawn(process.argv[2],['-y','-loglevel','error','-f','image2pipe','-framerate','30','-vcodec','mjpeg','-i','pipe:0','-an','-vcodec','libvpx','-b:v','4M','-deadline','realtime','-cpu-used','4',out],{stdio:['pipe','inherit','inherit']})
encoder.on('exit',code=>process.exitCode=code)
for(let i=0;i<300;i++)encoder.stdin.write(fs.readFileSync(source+String(i).padStart(3,'0')+'.jpg'))
encoder.stdin.end()

