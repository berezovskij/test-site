// Another script that could block interactions
// RebelBoost should optimize this
console.log('Blocking script 2 executing...');

function anotherHeavyTask() {
    const data = [];
    for (let i = 0; i < 1000; i++) {
        data.push({ id: i, value: Math.random() * 100 });
    }
    return data;
}

const blockingResult2 = anotherHeavyTask();
