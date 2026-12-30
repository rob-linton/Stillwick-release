const element = id => document.getElementById(id);
const player = element('player');
const watch = document.querySelector('.watch');
const entries = [
    [player.getAttribute('src'), player.getAttribute('poster'), element('meta').textContent,
        element('name').textContent, element('words').textContent],
    ['Landmarks/landmarks.mp4', 'Landmarks/East-landmarks.png', '32 seconds · Silent',
        'Among the landmarks',
        'Watch for a robin, butterflies, ducks and a dragonfly. In the evening the garden catches points of light. This second film isolates the scenery and lighting.']
];

const tabs = [...document.querySelectorAll('nav button')];
tabs.forEach((button, index) => {
    button.onclick = () => {
        player.pause();
        tabs.forEach(tab => tab.setAttribute('aria-pressed', String(tab === button)));
        const [source, poster, meta, title, words] = entries[index];
        player.poster = poster;
        player.src = source;
        element('meta').textContent = meta;
        element('name').textContent = title;
        element('words').textContent = words;
        element('film').href = source;
    };
});
watch.onclick = () => player.paused ? player.play() : player.pause();
player.onplay = () => watch.textContent = 'Pause film';
player.onpause = () => watch.textContent = 'Play film';
