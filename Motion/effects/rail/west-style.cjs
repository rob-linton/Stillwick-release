'use strict';

const ink = '#372427', honey = '#d79345', light = '#fff3b8';
const seed = i => {
  const a=4133.67*Math.sin(i*12.784+22.19);
  return a-Math.floor(a);
};

module.exports = { ink, honey, light, seed };
