import glsl from 'vite-plugin-glsl'
export default {
    base: '/threejs-rain-window/',  
    build: {
      outDir: 'docs',
    },
    plugins: [glsl()]
}
