require 'rails_helper'

RSpec.describe Tag, type: :model do
  describe 'защита системных тегов' do
    let!(:system_tag) { Tag.find_or_create_by!(name: 'отчетность') { |t| t.system = true } }
    let!(:regular_tag) { Tag.create!(name: 'очередная задача', system: false) }

    it 'не позволяет удалить системный тег' do
      expect { system_tag.destroy }.not_to change(Tag, :count)
      expect(system_tag.errors[:base]).to include('Запрещено изменять или удалять системные теги')
    end

    it 'не позволяет изменить имя системного тега' do
      system_tag.name = 'новое имя'
      expect(system_tag.save).to be_falsey
      expect(system_tag.errors[:base]).to include('Запрещено изменять или удалять системные теги')
    end

    it 'спокойно удаляет обычный тег' do
      expect { regular_tag.destroy }.to change(Tag, :count).by(-1)
    end
  end
end