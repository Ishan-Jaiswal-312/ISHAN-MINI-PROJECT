try {
    const d = new Date("Waiting for driver signal");
    console.log("toLocaleTimeString:", d.toLocaleTimeString("en-IN"));
} catch (e) {
    console.error("CAUGHT ERROR:", e.message);
}
