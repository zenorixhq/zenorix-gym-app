const quotes = [
  "One rep at a time.",
  "Show up, even on the hard days.",
  "Start where you are. Build from there.",
  "Give this set your full attention.",
  "Progress takes practice.",
  "Trust the work you put in.",
  "Build strength you can carry into life.",
  "Make time for the person you’re becoming.",
  "A little better than last time is enough.",
  "Finish with the same focus you started with."
];

const quote = document.querySelector("#quote");
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
let currentQuote = 0;

setInterval(() => {
  currentQuote = (currentQuote + 1) % quotes.length;
  if (reducedMotion.matches) {
    quote.textContent = quotes[currentQuote];
    return;
  }
  quote.style.opacity = "0";
  setTimeout(() => {
    quote.textContent = quotes[currentQuote];
    quote.style.opacity = "1";
  }, 180);
}, 4000);
