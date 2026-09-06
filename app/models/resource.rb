class Resource < ApplicationRecord
  belongs_to :resourceable, polymorphic: true, optional: true
  has_one_attached :file

  CATEGORIES = [
    "Documento", "Imagen", "Video", "Audio", "Presentación",
    "Hoja de cálculo", "PDF", "Otro"
  ].freeze

  FILE_TYPES = {
    "Documento"  => %w[doc docx odt rtf txt md],
    "Imagen"     => %w[jpg jpeg png gif bmp svg webp tiff tif ico],
    "Video"      => %w[mp4 webm ogg mov avi mkv flv wmv m4v],
    "Audio"      => %w[mp3 wav ogg oga flac aac m4a wma opus],
    "Presentación" => %w[ppt pptx odp key],
    "Hoja de cálculo" => %w[xls xlsx csv ods tsv],
    "PDF"        => %w[pdf],
    "Otro"       => []
  }.freeze

  ALL_EXTENSIONS = FILE_TYPES.values.flatten.freeze

  validates :name, presence: true
  validates :category, inclusion: { in: CATEGORIES }, allow_nil: true
  validate :acceptable_file

  before_save :infer_category, if: -> { category.blank? && file.attached? }

  scope :by_category, ->(cat) { where(category: cat) if cat.present? }

  def self.ransackable_attributes(auth_object = nil)
    %w[name description category]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[resourceable]
  end

  def file_icon
    return "bi-file-earmark" unless file.attached?
    ext = file.filename.extension.to_s.downcase
    case ext
    when "pdf"                            then "bi-file-earmark-pdf"
    when "doc", "docx", "odt", "rtf"      then "bi-file-earmark-word"
    when "xls", "xlsx", "csv", "ods"      then "bi-file-earmark-excel"
    when "ppt", "pptx", "odp"             then "bi-file-earmark-slides"
    when "jpg", "jpeg", "png", "gif", "bmp", "svg", "webp", "ico" then "bi-file-earmark-image"
    when "mp4", "webm", "mov", "avi", "mkv" then "bi-file-earmark-play"
    when "mp3", "wav", "ogg", "flac", "aac", "m4a" then "bi-file-earmark-music"
    when "txt", "md", "rtf"               then "bi-file-earmark-text"
    when "zip", "rar", "7z", "tar", "gz"  then "bi-file-earmark-zip"
    else "bi-file-earmark"
    end
  end

  def file_category
    return category if category.present?
    return "Otro" unless file.attached?
    ext = file.filename.extension.to_s.downcase
    FILE_TYPES.each do |cat, exts|
      return cat if exts.include?(ext)
    end
    "Otro"
  end

  def human_file_size
    return "" unless file.attached?
    bytes = file.byte_size
    if bytes < 1024
      "#{bytes} B"
    elsif bytes < 1_048_576
      "#{(bytes / 1024.0).round(1)} KB"
    else
      "#{(bytes / 1_048_576.0).round(1)} MB"
    end
  end

  private

  def acceptable_file
    return unless file.attached?
    ext = file.filename.extension.to_s.downcase
    unless ALL_EXTENSIONS.include?(ext)
      errors.add(:file, "formato no permitido (#{ext}). Tipos aceptados: #{ALL_EXTENSIONS.first(20).join(', ')}…")
    end
  end

  def infer_category
    ext = file.filename.extension.to_s.downcase
    FILE_TYPES.each do |cat, exts|
      if exts.include?(ext)
        self.category = cat
        return
      end
    end
    self.category = "Otro"
  end
end
