// This script blocks the main thread
// RebelBoost should add defer or async to optimize INP
console.log('Blocking script 1 executing...');

// Simulate heavy processing
function heavyComputation() {
    let result = 0;
    for (let i = 0; i < 1000; i++) {
        result += Math.sqrt(i);
    }
    return result;
}

const blockingResult1 = heavyComputation();
