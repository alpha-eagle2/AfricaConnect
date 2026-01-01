import Link from "next/link"

export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-b from-gray-50 to-white">
      {/* Navigation */}
      <nav className="border-b bg-white/80 backdrop-blur-sm sticky top-0 z-50">
        <div className="container mx-auto px-4 py-4 flex justify-between items-center">
          <div className="text-2xl font-bold text-gray-900">
            AfricaConnect
          </div>
          <div className="flex gap-4">
            <Link
              href="/auth/login"
              className="px-4 py-2 text-gray-700 hover:text-gray-900 transition-colors"
            >
              Login
            </Link>
            <Link
              href="/auth/signup"
              className="px-4 py-2 bg-gray-900 text-white rounded-md hover:bg-gray-800 transition-colors"
            >
              Sign Up
            </Link>
          </div>
        </div>
      </nav>

      {/* Hero Section */}
      <section className="container mx-auto px-4 py-20">
        <div className="max-w-4xl mx-auto text-center">
          <h1 className="text-5xl font-bold text-gray-900 mb-6">
            Connect African Startups with Investors
          </h1>
          <p className="text-xl text-gray-600 mb-8">
            A platform designed to bridge the gap between innovative African startups
            and forward-thinking investors across the continent and beyond.
          </p>
          <div className="flex gap-4 justify-center">
            <Link
              href="/auth/signup?role=founder"
              className="px-8 py-3 bg-gray-900 text-white rounded-md hover:bg-gray-800 transition-colors font-medium"
            >
              I'm a Founder
            </Link>
            <Link
              href="/auth/signup?role=investor"
              className="px-8 py-3 bg-white text-gray-900 border-2 border-gray-900 rounded-md hover:bg-gray-50 transition-colors font-medium"
            >
              I'm an Investor
            </Link>
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section className="container mx-auto px-4 py-20 bg-white">
        <div className="max-w-6xl mx-auto">
          <h2 className="text-3xl font-bold text-center text-gray-900 mb-12">
            Why Choose AfricaConnect?
          </h2>
          <div className="grid md:grid-cols-3 gap-8">
            <div className="p-6 border rounded-lg">
              <h3 className="text-xl font-semibold mb-3 text-gray-900">
                Verified Profiles
              </h3>
              <p className="text-gray-600">
                All startups and investors go through a verification process to ensure
                authenticity and trust.
              </p>
            </div>
            <div className="p-6 border rounded-lg">
              <h3 className="text-xl font-semibold mb-3 text-gray-900">
                Direct Messaging
              </h3>
              <p className="text-gray-600">
                Connect directly with founders or investors through our secure
                messaging system.
              </p>
            </div>
            <div className="p-6 border rounded-lg">
              <h3 className="text-xl font-semibold mb-3 text-gray-900">
                Smart Matching
              </h3>
              <p className="text-gray-600">
                Advanced filtering helps you find the perfect match based on industry,
                stage, and location.
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t bg-white mt-20">
        <div className="container mx-auto px-4 py-8 text-center text-gray-600">
          <p>&copy; 2024 AfricaConnect. All rights reserved.</p>
        </div>
      </footer>
    </div>
  )
}

