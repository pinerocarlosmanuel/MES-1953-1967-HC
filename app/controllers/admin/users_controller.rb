module Admin
  class UsersController < ApplicationController
    before_action :authorize_admin!

    def index
      @users = User.order(:role, :last_name, :first_name).page(params[:page])
      @stats = {
        total: User.count,
        students: User.student.count,
        teachers: User.teacher.count,
        admins: User.admin.count,
        events: Event.count,
        routes: Route.count,
        concept_maps: ConceptMap.count
      }
    end

    def new
      @user = User.new
    end

    def create
      @user = User.new(user_params)
      if @user.save
        redirect_to admin_users_path, notice: "Usuario creado exitosamente."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @user = User.find(params[:id])
    end

    def update
      @user = User.find(params[:id])
      updatable = user_params
      updatable = updatable.except(:password, :password_confirmation) if updatable[:password].blank?
      if @user.update(updatable)
        redirect_to admin_users_path, notice: "Usuario actualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @user = User.find(params[:id])
      if @user == current_user
        redirect_to admin_users_path, alert: "No puedes eliminar tu propia cuenta."
      else
        @user.destroy
        redirect_to admin_users_path, notice: "Usuario eliminado."
      end
    end

    private

    def authorize_admin!
      authorize! :manage, User
    end

    def user_params
      params.require(:user).permit(:email, :first_name, :last_name, :role, :password, :password_confirmation)
    end
  end
end
