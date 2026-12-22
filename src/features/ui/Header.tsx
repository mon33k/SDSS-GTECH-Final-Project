const Header = () => {
    return (
        <header className="relative z-40 w-full bg-white shadow">
            <div className="flex h-14 items-center justify-between px-3 sm:h-16 sm:px-4">
                <div className="flex min-w-0 items-center gap-2">
                    <img src="/green_roof.png" alt="Green roof icon" className="h-8 w-8 shrink-0 sm:h-10 sm:w-10" />
                    <span className="truncate text-base font-semibold text-black sm:text-xl">
                        Newtown Creek SDSS
                    </span>
                </div>

                <div className="flex items-center space-x-4 text-sm font-medium">
                    <span className="hidden text-black lg:inline">Green roof prioritization</span>
                    <span className="hidden text-black lg:inline">Greenpoint &amp; East Williamsburg</span>

                    <a
                        href="https://www.flaticon.com/free-icons/roof"
                        title="roof icons"
                        target="_blank"
                        rel="noreferrer"
                        className="text-xs text-gray-400 hover:text-blue-600"
                    >
                        Roof icons created by Magnific - Flaticon
                    </a>
                </div>
            </div>
        </header>
    )
}

export default Header
