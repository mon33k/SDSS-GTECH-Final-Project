import { useAppSelector } from '../../app/hooks'
import { selectScores } from '../scores/scoreSlice'

type SplashProps = {
    mapReady: boolean
}

export default function Splash({ mapReady }: SplashProps) {
    const { data, status } = useAppSelector(selectScores)
    const dataLoaded = data !== null || status === 'failed'

    if (dataLoaded && mapReady) {
        return null
    }

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-white">
            <div className="relative h-24 w-24">
                <div className="absolute inset-0 animate-spin rounded-full border-4 border-gray-200 border-t-green-600" />
                <img src="/green_roof.png" alt="" className="absolute inset-0 m-auto h-12 w-12" />
            </div>
        </div>
    )
}
