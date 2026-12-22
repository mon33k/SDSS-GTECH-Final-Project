import * as maplibregl from 'maplibre-gl'
import workerUrl from 'maplibre-gl/dist/maplibre-gl-worker.mjs?worker&url'
import { defaultCenter, defaultZoom } from '../../types/models'

maplibregl.setWorkerUrl(workerUrl)

export function createMap(container: HTMLDivElement) {
    const map = new maplibregl.Map({
        container,
        style: '/api/map-style/graybeard',   
        center: defaultCenter,
        zoom: defaultZoom,
    })

    map.addControl(new maplibregl.NavigationControl(), 'bottom-right')
    map.addControl(new maplibregl.ScaleControl({ unit: 'imperial' }), 'bottom-left')

    return map
}
