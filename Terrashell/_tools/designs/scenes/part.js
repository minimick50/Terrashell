// Generic ship-part presenter: index.html?scene=part&part=h1
import { present } from './_parts.js';
present(new URLSearchParams(location.search).get('part') || 'h1');
