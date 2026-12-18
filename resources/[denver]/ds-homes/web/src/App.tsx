import { Navigate, Route, Routes } from 'react-router-dom'
import Home from './pages/home'
import Properties from './pages/properties'
import Profile from './pages/profile'
import Settings from './pages/settings'
import Marketplace from './pages/marketplace'
import Listing from './pages/listing'
import Shop from './pages/shop'
import ShopItem from './pages/shop-item'
import FurnitureInventory from './pages/furniture-inventory'
import ManageResidents from './pages/manage-residents'
import Chest from './pages/chest'
import Intercom from './pages/intercom'
import Rentals from './pages/rentals'
import Notifications from './pages/notifications'
import Admin from './pages/admin'
import Wardrobe from './pages/wardrobe'
import IOSLayout from './components/layouts/IOSLayout'

export default function App() {
  return (
    <IOSLayout>
      <Routes>
        <Route path="/" element={<Properties />} />
        <Route path="/property/:id" element={<Home />} />
        <Route path="/marketplace" element={<Marketplace />} />
        <Route path="/listing/:id" element={<Listing />} />
        <Route path="/shop" element={<Shop />} />
        <Route path="/shop/:id" element={<ShopItem />} />
        <Route path="/profile" element={<Profile />} />
        <Route path="/settings" element={<Settings />} />
        <Route path="/furniture-inventory" element={<FurnitureInventory />} />
        <Route path="/manage-residents" element={<ManageResidents />} />
        <Route path="/chest" element={<Chest />} />
        <Route path="/intercom" element={<Intercom />} />
        <Route path="/rentals" element={<Rentals />} />
        <Route path="/notifications" element={<Notifications />} />
        <Route path="/admin" element={<Admin />} />
        <Route path="/wardrobe" element={<Wardrobe />} />
      </Routes>
    </IOSLayout>
  )
}
