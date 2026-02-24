// console.log("hello");
// setTimeout(() => {
//      console.log("name");
// }, 5000);
// console.log("argument");

let p=new Promise((resolve, reject)=>{
  console.log("I am fulfilled");
  setTimeout(()=> {
    alert("arived");
  },5000)
  resolve(true);
  console.log("no arrgument")
})
console.log(p);

let p2 = new Promise((resolve, reject)=>{
  console.log{"i am also fulfilled"}
  setTimeout(()=>{
    alert("gone")
    reject();
  },5000)
  reject();
  console.log("no argument")
})
console.log(p2); 