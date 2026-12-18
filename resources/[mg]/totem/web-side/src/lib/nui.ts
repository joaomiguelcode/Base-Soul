import { getResourceName } from "./fivem"
import { isFiveMEnvironment } from "./fivem"

// Mock data para desenvolvimento
const mockProducts = [
  {
    id: 1,
    name: "Hambúrguer Clássico",
    description: "Pão, carne, queijo, alface e tomate",
    price: 25.90,
    image: "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400",
    available: 15,
    capacity: 50,
    category: "COMBOS",
    index: 1
  },
  {
    id: 2,
    name: "Batata Frita",
    description: "Porção de batatas fritas crocantes",
    price: 12.50,
    image: "https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400",
    available: 30,
    capacity: 50,
    category: "ACOMPANHAMENTOS",
    index: 2
  },
  {
    id: 3,
    name: "Refrigerante",
    description: "Coca-Cola, Pepsi ou Guaraná - 500ml",
    price: 8.00,
    image: "https://images.unsplash.com/photo-1554866585-cd94860890b7?w=400",
    available: 45,
    capacity: 50,
    category: "BEBIDAS",
    index: 3
  },
  {
    id: 4,
    name: "Combo Executivo",
    description: "Hambúrguer + Batata + Refrigerante",
    price: 38.90,
    image: "https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=400",
    available: 8,
    capacity: 20,
    category: "COMBOS",
    index: 4
  },
  {
    id: 5,
    name: "Sorvete",
    description: "Casquinha de sorvete - vários sabores",
    price: 6.50,
    image: "https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400",
    available: 20,
    capacity: 30,
    category: "SOBREMESAS",
    index: 5
  },
  {
    id: 6,
    name: "Água Mineral",
    description: "Água mineral natural - 500ml",
    price: 4.50,
    image: "https://images.unsplash.com/photo-1548839140-5a9415c48d95?w=400",
    available: 50,
    capacity: 50,
    category: "BEBIDAS",
    index: 6
  }
]

export async function nuiRequest<T = any>(eventName: string, data: any = {}): Promise<T> {
  const isFiveM = isFiveMEnvironment()
  
  // Retornar dados mock em desenvolvimento
  if (!isFiveM) {
    if (eventName === 'getTotemStock') {
      return {
        success: true,
        data: {
          restaurant: {
            id: 1,
            name: "Burger Soul",
            image: "https://ui-avatars.com/api/?name=Burger+Soul&background=56c4f2&color=fff&size=128"
          },
          products: mockProducts,
          canManage: true
        }
      } as T
    }
    
    if (eventName === 'purchaseTotemItem') {
      return {
        success: true,
        quantity: data.quantity || 1
      } as T
    }
    
    if (eventName === 'getTotemStockStaff') {
      return {
        success: true,
        data: {
          restaurant: {
            id: 1,
            name: "Burger Soul",
            image: "https://ui-avatars.com/api/?name=Burger+Soul&background=56c4f2&color=fff&size=128"
          },
          products: mockProducts
        }
      } as T
    }
    
    if (eventName === 'closeNUI') {
      return { success: true } as T
    }
    
    return { success: true } as T
  }

  const resourceName = getResourceName()

  try {
    const response = await fetch(`https://${resourceName}/${eventName}`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=UTF-8"
      },
      body: JSON.stringify(data)
    })

    return await response.json()
  } catch (error) {
    return { success: false, message: "Erro de comunicação" } as T
  }
}

